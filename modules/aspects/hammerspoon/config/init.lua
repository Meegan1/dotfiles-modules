-- cmd+drag window management, Hyprland-style mouse bindings:
--
--   cmd + left-drag   -> drag the window under the cursor, exactly like
--                        dragging it by its title bar
--   cmd + right-drag  -> resize the window under the cursor from the
--                        nearest corner
--
-- A stationary cmd+click is re-posted untouched, so normal cmd+click
-- semantics (open link in new tab, ...) keep working; only real drags are
-- claimed. Tiled AeroSpace windows behave the same as when dragged by their
-- title bar natively (AeroSpace re-tiles them on release).

local log = hs.logger.new("cmddrag", "info")

-- expose the hs CLI for remote debugging (`hs -c '...'`)
local okIpc, errIpc = pcall(require, "hs.ipc")
if not okIpc then log.w("hs.ipc unavailable: " .. tostring(errIpc)) end

local DRAG_THRESHOLD = 8     -- px before a press counts as a drag
local MIN_W, MIN_H = 120, 60 -- resize clamp

local types = hs.eventtap.event.types

hs.window.animationDuration = 0

-- Topmost window whose frame contains pos (hs frames and
-- hs.mouse.absolutePosition() share top-left-origin screen coordinates).
local function windowAt(pos)
  for _, win in ipairs(hs.window.orderedWindows()) do
    local id = win:id()
    if id and not win:isMinimized() then
      local f = win:frame()
      if pos.x >= f.x and pos.x <= f.x + f.w and pos.y >= f.y and pos.y <= f.y + f.h then
        return win
      end
    end
  end
  return nil
end

local state = nil
-- Marks the next synthetic mouse-down so the tap passes it through instead
-- of starting a new gesture (the replayed click re-enters this eventtap).
local bypassDown = { left = false, right = false }

local function flagsCmdOnly(e)
  local f = e:getFlags()
  return f.cmd == true and not f.ctrl and not f.alt and not f.shift
end

local function replayClick(gesture)
  bypassDown[gesture.button] = true
  local downType = gesture.button == "left" and types.leftMouseDown or types.rightMouseDown
  local upType = gesture.button == "left" and types.leftMouseUp or types.rightMouseUp
  hs.eventtap.event.newMouseEvent(downType, gesture.start, { cmd = true }):post()
  hs.eventtap.event.newMouseEvent(upType, gesture.start, { cmd = true }):post()
end

local function moveWindow(gesture, pos)
  gesture.win:setTopLeft({
    x = gesture.frame.x + (pos.x - gesture.anchor.x),
    y = gesture.frame.y + (pos.y - gesture.anchor.y),
  })
end

local function resizeWindow(gesture, pos)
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
  gesture.win:setFrame(nf)
end

local function handler(e)
  local t = e:getType()

  if t == types.leftMouseDown or t == types.rightMouseDown then
    local button = t == types.leftMouseDown and "left" or "right"
    if bypassDown[button] then
      bypassDown[button] = false
      return false
    end
    if state or not flagsCmdOnly(e) then return false end
    local pos = hs.mouse.absolutePosition()
    local win = windowAt(pos)
    if not win or win:isMinimized() or win:isFullScreen() then return false end
    state = {
      button = button,
      win = win,
      pending = true,
      start = pos,
    }
    return true -- swallow; classify on first movement
  end

  if not state then return false end

  local dragType = state.button == "left" and types.leftMouseDragged or types.rightMouseDragged
  local upType = state.button == "left" and types.leftMouseUp or types.rightMouseUp

  if t == dragType then
    local pos = hs.mouse.absolutePosition()
    local dx, dy = pos.x - state.start.x, pos.y - state.start.y
    if state.pending then
      if dx * dx + dy * dy >= DRAG_THRESHOLD * DRAG_THRESHOLD then
        -- take over the gesture: grab the window at its live frame
        if state.button == "left" then
          state.win:focus() -- a native drag focuses the grabbed window
        else
          local f = state.win:frame()
          state.edge = {
            left = state.start.x - f.x < f.x + f.w - state.start.x,
            top = state.start.y - f.y < f.y + f.h - state.start.y,
          }
        end
        state.frame = state.win:frame()
        state.anchor = pos
        state.pending = false
      end
    elseif state.button == "left" then
      moveWindow(state, pos)
    else
      resizeWindow(state, pos)
    end
    return true
  end

  if t == upType then
    if state.pending then
      -- stationary cmd+click: hand it back to the app untouched
      replayClick(state)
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
    state = nil
    return false
  end
  return res
end)
tap:start()
log.i("cmddrag loaded; eventtap started")

-- macOS disables event taps that take too long in a callback; restart it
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

-- Reload when the declarative config changes (e.g. after a nix switch).
local reloadTimer = nil
hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", function()
  if reloadTimer then reloadTimer:stop() end
  reloadTimer = hs.timer.doAfter(1, hs.reload)
end):start()
