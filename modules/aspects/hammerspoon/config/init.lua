-- cmd+drag window management, Hyprland-style mouse bindings:
--
--   cmd + left-drag   -> drag the window under the cursor by its body,
--                        like grabbing the title bar
--   cmd + right-drag  -> resize the window under the cursor from the
--                        nearest corner/edge
--
-- A stationary cmd+click is re-posted as a faithful click (click state 1),
-- so normal cmd+click semantics (open link in new tab, ...) keep working;
-- only real drags are claimed.
--
-- AeroSpace interplay: floating windows are moved/resized directly. Tiled
-- windows are managed by AeroSpace and can't follow the mouse, so a
-- left-drag floats the grabbed window first and re-tiles it on drop —
-- swapping it with the tiled window it was dropped on (dropping over empty
-- space just returns it to its tile, and dropping it on another monitor
-- moves it to that monitor's visible workspace). A right-drag resizes the
-- tile itself via `aerospace resize`, so the neighbours reflow like
-- Hyprland's tiled resize.

local log = hs.logger.new("cmddrag", "info")

-- expose the hs CLI for remote debugging (`hs -c '...'`)
local okIpc, errIpc = pcall(require, "hs.ipc")
if not okIpc then log.w("hs.ipc unavailable: " .. tostring(errIpc)) end

local DEBUG = false -- eventtap trace logging; flip on to debug from `hs -c`
local function dbg(...)
  if DEBUG then log.i(...) end
end

local DRAG_THRESHOLD = 8      -- px before a press counts as a drag
local MIN_W, MIN_H = 120, 60  -- floating resize clamp
local RESIZE_STEP = 12        -- px per `aerospace resize` increment
local RESIZE_FLUSH_EVERY = 0.03

local types = hs.eventtap.event.types

hs.window.animationDuration = 0

--------------------------------------------------------------------------

-- The aerospace CLI lives in the HM profile, which isn't on the launchd
-- PATH, so resolve it once at startup.
local aerospace
for _, candidate in ipairs({
  "/etc/profiles/per-user/" .. (os.getenv("USER") or "") .. "/bin/aerospace",
  os.getenv("HOME") .. "/.nix-profile/bin/aerospace",
  "/run/current-system/sw/bin/aerospace",
  "/opt/homebrew/bin/aerospace",
  "/usr/local/bin/aerospace",
}) do
  if hs.fs.attributes(candidate) then
    aerospace = candidate
    break
  end
end
if not aerospace then
  log.w("aerospace binary not found; tiled-window handling disabled")
end

-- Run an aerospace command; return stdout, or nil on failure.
local function aero(args)
  if not aerospace then return nil end
  local output, _, _, rc = hs.execute(aerospace .. " " .. args)
  if DEBUG then dbg("aero: " .. args .. " => rc=" .. tostring(rc)) end
  if rc ~= 0 then return nil end
  return output
end

-- window-id -> parent container layout ("floating" for floated windows)
local function windowLayouts()
  local out = aero("list-windows --all --format '%{window-id} %{window-layout}'")
  if not out then return {} end
  local layouts = {}
  for id, layout in out:gmatch("(%d+)%s+([%w_]+)") do
    layouts[tonumber(id)] = layout
  end
  return layouts
end

local function isTiled(winId, layouts)
  local layout = layouts[winId]
  return layout ~= nil and layout:find("floating", 1, true) == nil
end

--------------------------------------------------------------------------

-- Topmost window whose frame contains pos (hs frames and event locations
-- share top-left-origin screen coordinates).
local function windowAt(pos, excludeId)
  for _, win in ipairs(hs.window.orderedWindows()) do
    local id = win:id()
    if id and id ~= excludeId and not win:isMinimized() then
      local f = win:frame()
      if pos.x >= f.x and pos.x <= f.x + f.w and pos.y >= f.y and pos.y <= f.y + f.h then
        return win
      end
    end
  end
  return nil
end

local function insideFrame(pos, f)
  return pos.x >= f.x and pos.x <= f.x + f.w and pos.y >= f.y and pos.y <= f.y + f.h
end

local state = nil
-- Marks the next synthetic mouse-down so the tap passes it through instead
-- of starting a new gesture (the replayed click re-enters this eventtap).
local bypassDown = { left = false, right = false }

local function flagsCmdOnly(e)
  local f = e:getFlags()
  return f.cmd == true and not f.ctrl and not f.alt and not f.shift
end

-- Synthetic events default to click state 0, which apps reject as "not a
-- click" (a cmd+click on a link does nothing); a real click is state 1.
-- A small down->up gap keeps a zero-duration click from being dropped;
-- the sleep is bounded and finishMove already sleeps longer in the tap.
local function replayClick(gesture)
  bypassDown[gesture.button] = true
  local downType = gesture.button == "left" and types.leftMouseDown or types.rightMouseDown
  local upType = gesture.button == "left" and types.leftMouseUp or types.rightMouseUp
  local CLICK_STATE = hs.eventtap.event.properties.mouseEventClickState
  -- newMouseEvent wants a list of modifier names: the { cmd = true } map
  -- style is silently ignored and posts the click with no flags at all,
  -- which turns a cmd+click into a plain click
  hs.eventtap.event.newMouseEvent(downType, gesture.start, { "cmd" })
    :setProperty(CLICK_STATE, 1)
    :post()
  hs.timer.usleep(20000)
  hs.eventtap.event.newMouseEvent(upType, gesture.start, { "cmd" })
    :setProperty(CLICK_STATE, 1)
    :post()
end

local function moveWindow(gesture, pos)
  gesture.win:setTopLeft({
    x = gesture.frame.x + (pos.x - gesture.anchor.x),
    y = gesture.frame.y + (pos.y - gesture.anchor.y),
  })
end

local function queueFloatResize(gesture, pos)
  local f = gesture.frame
  local dx, dy = pos.x - gesture.anchor.x, pos.y - gesture.anchor.y
  local nf = { x = f.x, y = f.y, w = f.w, h = f.h }
  if gesture.edge.left then
    nf.x, nf.w = f.x + dx, f.w - dx
  else
    nf.w = f.w + dx
  end
  if gesture.edge.top then
    nf.y, nf.h = f.y + dy, f.h - dy
  else
    nf.h = f.h + dy
  end
  if nf.w < MIN_W then
    if gesture.edge.left then nf.x = f.x + f.w - MIN_W end
    nf.w = MIN_W
  end
  if nf.h < MIN_H then
    if gesture.edge.top then nf.y = f.y + f.h - MIN_H end
    nf.h = MIN_H
  end
  gesture.targetFrame = nf
end

-- apply the latest resize target; runs on a timer outside the eventtap so
-- AX round-trips can't pile up in the app's main queue and lag the cursor
local function flushFloatResize(gesture)
  if state == nil or gesture ~= state then return end
  if gesture.targetFrame then
    gesture.win:setFrame(gesture.targetFrame)
    gesture.targetFrame = nil
  end
end

-- Flush accumulated resize deltas into the tiling; runs on a timer outside
-- the eventtap so the CLI round-trips can't get the tap disabled.
local function flushTiledResize(gesture)
  if state == nil or gesture ~= state then return end
  local function axis(dimension, want, issued)
    if want == issued then return issued end
    local delta = want - issued
    local amount = (delta > 0 and "+" or "-") .. math.abs(delta) * RESIZE_STEP
    if aero("resize --window-id " .. gesture.winId .. " " .. dimension .. " " .. amount) then
      return want
    end
    return issued
  end
  gesture.issued.w = axis("width", gesture.want.w, gesture.issued.w)
  gesture.issued.h = axis("height", gesture.want.h, gesture.issued.h)
end

-- AeroSpace orders monitors left-to-right; match that to map a screen to
-- its AeroSpace monitor index
local function monitorIndex(screen)
  local screens = hs.screen.allScreens()
  table.sort(screens, function(a, b)
    local fa, fb = a:fullFrame(), b:fullFrame()
    if fa.x ~= fb.x then return fa.x < fb.x end
    return fa.y < fb.y
  end)
  for i, s in ipairs(screens) do
    if s:id() == screen:id() then return i end
  end
  return nil
end

-- The screen a point is on; falls back to the nearest screen for points in
-- the dead zones between displays
local function screenAt(pos)
  local best, bestDist
  for _, screen in ipairs(hs.screen.allScreens()) do
    local f = screen:fullFrame()
    if pos.x >= f.x and pos.x <= f.x + f.w and pos.y >= f.y and pos.y <= f.y + f.h then
      return screen
    end
    local cx, cy = f.x + f.w / 2, f.y + f.h / 2
    local d = (pos.x - cx) ^ 2 + (pos.y - cy) ^ 2
    if not bestDist or d < bestDist then
      best, bestDist = screen, d
    end
  end
  return best
end

-- On drop: put a window we pulled out of the tiling back in, and if it was
-- dropped over another tiled window, swap the two — AeroSpace's own
-- equivalent of a mouse-drag reorder.
local function finishMove(gesture, pos)
  if not gesture.weFloated then return end -- was already floating: leave it be
  dbg("finishMove: originScreenId=" .. tostring(gesture.originScreenId) .. " pos=" .. math.floor(pos.x) .. "," .. math.floor(pos.y))
  -- dropped on another monitor: move the node to that monitor's visible
  -- workspace and tile it there, like Hyprland's cross-monitor drop
  local dropScreen = screenAt(pos)
  dbg("finishMove: dropScreen=" .. (dropScreen and (dropScreen:name() .. "/" .. tostring(dropScreen:id())) or "nil"))
  if dropScreen and dropScreen:id() ~= gesture.originScreenId then
    local idx = monitorIndex(dropScreen)
    local ws = idx and aero("list-workspaces --monitor " .. idx .. " --visible --format '%{workspace}'")
    ws = ws and ws:match("%S+")
    dbg("finishMove: cross-monitor idx=" .. tostring(idx) .. " ws=" .. tostring(ws))
    if ws then
      aero("move-node-to-workspace --window-id " .. gesture.winId .. " --focus-follows-window " .. ws)
      aero("layout --window-id " .. gesture.winId .. " tiling")
    end
    return
  end

  aero("layout --window-id " .. gesture.winId .. " tiling")
  local target = windowAt(pos, gesture.winId)
  if not target then return end -- dropped over empty space: back to its tile
  if insideFrame(pos, gesture.originFrame) then return end -- never really left its tile
  if target:screen():id() ~= gesture.win:screen():id() then return end
  local targetId = target:id()
  if not isTiled(targetId, windowLayouts()) then return end

  -- walk the dragged window toward the hovered window's tile
  local tf = target:frame()
  for _ = 1, 4 do
    hs.timer.usleep(20000) -- let AX catch up with aerospace
    local f = gesture.win:frame()
    if math.abs(f.x - tf.x) <= 10 and math.abs(f.y - tf.y) <= 10 then break end
    local dir
    if
      math.abs((tf.x + tf.w / 2) - (f.x + f.w / 2))
      >= math.abs((tf.y + tf.h / 2) - (f.y + f.h / 2))
    then
      dir = (tf.x + tf.w / 2) > (f.x + f.w / 2) and "right" or "left"
    else
      dir = (tf.y + tf.h / 2) > (f.y + f.h / 2) and "down" or "up"
    end
    if not aero("swap --window-id " .. gesture.winId .. " " .. dir) then break end
  end
end

-- Classify a press that crossed the drag threshold.
local function engage(gesture, pos)
  gesture.pending = false
  gesture.frame = gesture.win:frame()
  gesture.anchor = pos
  gesture.originScreenId = gesture.win:screen():id()

  if gesture.button == "right" then
    gesture.edge = {
      left = gesture.start.x - gesture.frame.x < gesture.frame.x + gesture.frame.w - gesture.start.x,
      top = gesture.start.y - gesture.frame.y < gesture.frame.y + gesture.frame.h - gesture.start.y,
    }
  else
    -- focus like a native drag would, but outside the eventtap callback so
    -- a slow AX round-trip can't get the tap disabled
    local win = gesture.win
    hs.timer.doAfter(0.001, function() win:focus() end)
  end

  local layouts = windowLayouts()
  if not isTiled(gesture.winId, layouts) then
    gesture.mode = gesture.button == "left" and "moveFloat" or "resizeFloat"
    if gesture.mode == "resizeFloat" then
      gesture.targetFrame = nil
      gesture.flushTimer = hs.timer.doEvery(RESIZE_FLUSH_EVERY, function()
        flushFloatResize(gesture)
      end)
    end
  elseif gesture.button == "left" then
    -- detach from the tiling so the window can follow the mouse freely;
    -- `layout floating` is an idempotent set, not a toggle
    gesture.originFrame = gesture.frame
    if aero("layout --window-id " .. gesture.winId .. " floating") then
      gesture.weFloated = true
    end
    gesture.mode = "moveFloat"
  else
    -- keep the window tiled: resize the tile via aerospace, neighbours
    -- reflow like Hyprland's tiled resize
    gesture.mode = "resizeTiled"
    gesture.want = { w = 0, h = 0 }
    gesture.issued = { w = 0, h = 0 }
    gesture.flushTimer = hs.timer.doEvery(RESIZE_FLUSH_EVERY, function()
      flushTiledResize(gesture)
    end)
  end
end

local function handler(e)
  local t = e:getType()

  if t == types.leftMouseDown or t == types.rightMouseDown then
    local button = t == types.leftMouseDown and "left" or "right"
    dbg("down: btn=" .. button .. " flags=" .. (DEBUG and hs.inspect(e:getFlags()) or ""))
    if bypassDown[button] then
      bypassDown[button] = false
      return false
    end
    if state or not flagsCmdOnly(e) then return false end
    local pos = e:location()
    local win = windowAt(pos)
    dbg("down window: " .. (win and win:title() or "nil"))
    if not win or win:isMinimized() or win:isFullScreen() then return false end
    state = {
      button = button,
      win = win,
      winId = win:id(),
      pending = true,
      start = pos,
    }
    return true -- swallow; classify on first movement
  end

  if not state then return false end

  local dragType = state.button == "left" and types.leftMouseDragged or types.rightMouseDragged
  local upType = state.button == "left" and types.leftMouseUp or types.rightMouseUp

  if t == dragType then
    local pos = e:location()
    local dx, dy = pos.x - state.start.x, pos.y - state.start.y
    if state.pending then
      if dx * dx + dy * dy >= DRAG_THRESHOLD * DRAG_THRESHOLD then
        engage(state, pos)
        dbg("engaged mode=" .. tostring(state.mode))
      end
    elseif state.mode == "moveFloat" then
      moveWindow(state, pos)
    elseif state.mode == "resizeFloat" then
      queueFloatResize(state, pos)
    elseif state.mode == "resizeTiled" then
      state.want.w = math.floor(((state.edge.left and -1 or 1) * (pos.x - state.anchor.x)) / RESIZE_STEP)
      state.want.h = math.floor(((state.edge.top and -1 or 1) * (pos.y - state.anchor.y)) / RESIZE_STEP)
    end
    return true
  end

  if t == upType then
    if state.flushTimer then
      state.flushTimer:stop()
      state.flushTimer = nil
    end
    if state.mode == "resizeTiled" then
      flushTiledResize(state) -- apply whatever is still accumulated
    elseif state.mode == "resizeFloat" then
      flushFloatResize(state) -- land on the latest cursor position
    end
    if state.pending then
      -- stationary cmd+click: hand it back to the app untouched
      replayClick(state)
    elseif state.mode == "moveFloat" then
      finishMove(state, e:location())
    end
    state = nil
    return true
  end

  return false
end

if not hs.accessibilityState(true) then
  hs.alert.show("Hammerspoon needs Accessibility access for cmd+drag window control")
end

local tap = hs.eventtap.new({
  types.leftMouseDown,
  types.leftMouseDragged,
  types.leftMouseUp,
  types.rightMouseDown,
  types.rightMouseDragged,
  types.rightMouseUp,
}, function(e)
  local ok, res = pcall(handler, e)
  if not ok then
    log.e(tostring(res))
    if state and state.flushTimer then
      state.flushTimer:stop()
    end
    state = nil
    return false
  end
  return res
end)
tap:start()
log.i("cmddrag loaded; eventtap started")

-- macOS disables event taps whose callbacks take too long; restart it
hs.timer.doEvery(10, function()
  if not tap:isEnabled() then
    log.w("eventtap was disabled by the system; restarting")
    tap:stop()
    tap:start()
  end
end)

-- inspect from the console / `hs -c`
CMDDRAG = {
  tap = tap,
  state = function() return state end,
  windowAt = windowAt,
}
