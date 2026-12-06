--###############
--## MONITORS ###
--###############

-- See https://wiki.hyprland.org/Configuring/Monitors/
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1,
})

hl.monitor({
	output = "desc:ASUSTek COMPUTER INC PG32UCDM3 TCLMAS018602",
	mode = "3840x2160@240",
	position = "0x0",
	vrr = 2,
	scale = 1,
	bitdepth = 10,
	cm = "hdredid",
	sdr_min_luminance = 0.0,
	sdr_max_luminance = 500,
	min_luminance = 0.05,
	max_luminance = 1000,
	disabled = false,
})

hl.monitor({
	output = "desc:Ancor Communications Inc ASUS PB287Q 0x000042CA",
	mode = "3840x2160@60",
	position = "3840x0",
	scale = 1,
	vrr = 0,
	disabled = false,
})

hl.monitor({
	output = "desc:Samsung Electric Company Q95A 0x01000E00",
	mode = "3840x2160@119.88Hz",
	position = "-3840x0",
	scale = 1,
	vrr = 1,
	disabled = false,
})

--##################
--## MY PROGRAMS ###
--##################

-- See https://wiki.hyprland.org/Configuring/Keywords/

-- Set programs that you use
local terminal = "ghostty"
local fileManager = "nautilus"
local menu = "vicinae toggle"
local browser = "zen-beta"
local _1password = "1password"
local meegbar = "meegbar"

--################
--## AUTOSTART ###
--################

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:

-- exec-once = $terminal
-- exec-once = nm-applet &
-- exec-once = waybar & hyprpaper & firefox
-- Set the hyprland instance signature for tmux when hyprland starts, fixes issues with restarting hyprland

--############################
--## ENVIRONMENT VARIABLES ###
--############################

-- See https://wiki.hyprland.org/Configuring/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

--####################
--## LOOK AND FEEL ###
--####################

-- Refer to https://wiki.hyprland.org/Configuring/Variables/

-- https://wiki.hyprland.org/Configuring/Variables/#general

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.animation({
	leaf = "global",
	enabled = true,
	speed = 10,
	bezier = "default",
})
hl.animation({
	leaf = "border",
	enabled = true,
	speed = 5.39,
	bezier = "easeOutQuint",
})
hl.animation({
	leaf = "windows",
	enabled = true,
	speed = 2,
	bezier = "easeOutQuint",
})
hl.animation({
	leaf = "windowsIn",
	enabled = true,
	speed = 4.1,
	bezier = "easeOutQuint",
	style = "popin 87%",
})
hl.animation({
	leaf = "windowsOut",
	enabled = true,
	speed = 1.49,
	bezier = "linear",
	style = "popin 87%",
})
hl.animation({
	leaf = "fadeIn",
	enabled = true,
	speed = 1.73,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "fadeOut",
	enabled = true,
	speed = 1.46,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "fade",
	enabled = true,
	speed = 3.03,
	bezier = "quick",
})
hl.animation({
	leaf = "layers",
	enabled = true,
	speed = 3.81,
	bezier = "easeOutQuint",
})
hl.animation({
	leaf = "layersIn",
	enabled = true,
	speed = 4,
	bezier = "easeOutQuint",
	style = "fade",
})
hl.animation({
	leaf = "layersOut",
	enabled = true,
	speed = 1.5,
	bezier = "linear",
	style = "fade",
})
hl.animation({
	leaf = "fadeLayersIn",
	enabled = true,
	speed = 1.79,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "fadeLayersOut",
	enabled = true,
	speed = 1.39,
	bezier = "almostLinear",
})
hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 1.94,
	bezier = "almostLinear",
	style = "fade",
})
hl.animation({
	leaf = "workspacesIn",
	enabled = false,
})
hl.animation({
	leaf = "workspacesOut",
	enabled = false,
})
hl.animation({
	leaf = "zoomFactor",
	enabled = true,
	speed = 7,
	bezier = "quick",
})

hl.layer_rule({
	name = "vicinae-blur",
	match = {
		namespace = "vicinae",
	},
	blur = true,
	no_anim = true,
	-- TODO: manual review — unmapped layer rule: "ignore_alpha"
})

hl.workspace_rule({
	workspace = "1",
	monitor = "desc:ASUSTek COMPUTER INC PG32UCDM3 TCLMAS018602",
	default = true,
})

hl.workspace_rule({
	workspace = "9",
	monitor = "desc:Samsung Electric Company Q95A 0x01000E00",
	default = true,
})

hl.workspace_rule({
	workspace = "10",
	monitor = "desc:Ancor Communications Inc ASUS PB287Q 0x000042CA",
	default = true,
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + X", hl.dsp.window.close())
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pin())
hl.bind(mainMod .. " + SHIFT + T", function()
	local workspace = hl.get_active_workspace()
	local currentWindow = hl.get_active_window()

	if workspace == nil or currentWindow == nil then
		return
	end

	local toggleFloat = not currentWindow.floating

	local windows = workspace.get_windows(workspace)

	for _, window in ipairs(windows) do
		if toggleFloat then
			hl.dispatch(hl.dsp.window.float({
				action = "enable",
				window = window,
			}))
		else
			hl.dispatch(hl.dsp.window.float({
				action = "disable",
				window = window,
			}))
		end
	end
end)
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + SHIFT + SPACE", hl.dsp.exec_cmd(_1password .. " --quick-access"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(_1password .. " --toggle"))
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd("vicinae vicinae://launch/clipboard/history"))
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd(meegbar .. " toggle-tray"))

hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "d" }))

hl.bind(mainMod .. " + CTRL + h", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + l", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + k", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + j", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true })

hl.bind(mainMod .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. " + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind(mainMod .. " + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind(mainMod .. " + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))

hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + SHIFT + apostrophe", hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind(mainMod .. " + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind(mainMod .. " + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
hl.bind(mainMod .. " + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
hl.bind(mainMod .. " + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize())

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 10%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), { locked = true, repeating = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind(mainMod .. " + SHIFT + S", hl.dsp.submap("hyprcap"))
hl.define_submap("hyprcap", function()
	hl.bind("S", function()
		local mon = hl.get_active_monitor()
		local n = mon and mon.id or 0
		hl.exec_cmd("hyprcap shot region --copy --freeze")
		hl.dispatch(hl.dsp.submap("reset"))
	end)

	hl.bind("W", function()
		hl.exec_cmd("hyprcap shot window --copy --freeze")
		hl.dispatch(hl.dsp.submap("reset"))
	end)

	hl.bind("M", function()
		hl.exec_cmd("hyprcap shot monitor:active --copy --freeze")
		hl.dispatch(hl.dsp.submap("reset"))
	end)

	hl.bind("SHIFT + M", function()
		hl.exec_cmd("hyprcap shot monitor --copy --freeze")
		hl.dispatch(hl.dsp.submap("reset"))
	end)

	hl.bind("ESCAPE", hl.dsp.submap("reset"))
end)

hl.window_rule({
	name = "float-media-pip",
	match = {
		title = "^(Picture-in-Picture)$",
	},
	float = true,
	pin = true,
	move = "monitor_w-window_w-7 monitor_h-window_h-7",
})

hl.window_rule({
	name = "suppress-maximize-events",
	match = {
		class = ".*",
	},
	-- Ignore maximize requests from all apps. You'll probably like this.
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	-- Fix some dragging issues with XWayland
	no_focus = true,
})

hl.window_rule({
	name = "move-hyprland-run",
	match = {
		class = "hyprland-run",
	},
	move = "20 monitor_h-120",
	float = true,
})

hl.window_rule({
	name = "float-nm-connection-editor",
	match = {
		class = "nm-connection-editor",
	},
	float = true,
	move = "monitor_w-window_w-11 monitor_h*0.046",
	size = "monitor_w*0.3 monitor_h*0.4",
})

hl.window_rule({
	name = "float-nautilus-previewer",
	match = {
		class = "org.gnome.NautilusPreviewer",
	},
	float = true,
})

hl.window_rule({
	name = "float-pavucontrol",
	match = {
		class = "org.pulseaudio.pavucontrol",
	},
	float = true,
	move = "monitor_w-window_w-40 monitor_h*0.046",
	size = "monitor_w*0.25 monitor_h*0.4",
})

-- Hide XWayland helper windows that have an empty title (common for Wine tray/menu helpers)
hl.window_rule({
	name = "hide-wine-helper-windows",
	match = {
		xwayland = true,
		title = "^$",
		class = "^$",
		initial_class = "^$",
		initial_title = "^$",
	},
	opacity = "0.0",
	float = true,
	no_blur = true,
})

-- Hide the xembedsniproxy container window that Wine tray icons are embedded
-- into (it sets _NET_WM_WINDOW_OPACITY 0 itself, which Hyprland ignores here)
hl.window_rule({
	name = "hide-xembedsniproxy-container",
	match = {
		xwayland = true,
		class = "^xembedsniproxy$",
	},
	opacity = "0.0",
	float = true,
	no_blur = true,
})

hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 5,
		border_size = 2,
		-- https://wiki.hyprland.org/Configuring/Variables/#variable-types for info about colors
		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		-- Set to true enable resizing windows by clicking and dragging on borders and gaps
		resize_on_border = false,
		-- Please see https://wiki.hyprland.org/Configuring/Tearing/ before you turn this on
		allow_tearing = true,
		layout = "dwindle",
	},
	render = {
		cm_auto_hdr = 2,
		use_fp16 = 1,
		cm_sdr_eotf = "gamma22",
	},
	-- https://wiki.hyprland.org/Configuring/Variables/#decoration
	decoration = {
		rounding = 10,
		-- Change transparency of focused and unfocused windows
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},
		-- https://wiki.hyprland.org/Configuring/Variables/#blur
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},
	-- https://wiki.hyprland.org/Configuring/Variables/#animations
	animations = {
		enabled = true,
		-- Default animations, see https://wiki.hyprland.org/Configuring/Animations/ for more
	},
	-- vicinae animation and blur rules
	-- Ref https://wiki.hyprland.org/Configuring/Workspace-Rules/
	-- "Smart gaps" / "No gaps when only"
	-- uncomment all if you wish to use that.
	-- workspace = w[tv1], gapsout:0, gapsin:0
	-- workspace = f[1], gapsout:0, gapsin:0
	-- windowrulev2 = bordersize 0, floating:0, onworkspace:w[tv1]
	-- windowrulev2 = rounding 0, floating:0, onworkspace:w[tv1]
	-- windowrulev2 = bordersize 0, floating:0, onworkspace:f[1]
	-- windowrulev2 = rounding 0, floating:0, onworkspace:f[1]
	-- See https://wiki.hyprland.org/Configuring/Dwindle-Layout/ for more
	dwindle = {
		-- pseudotile = true # Master switch for pseudotiling. Enabling is bound to mainMod + P in the keybinds section below
		preserve_split = true, -- You probably want this
	},
	-- See https://wiki.hyprland.org/Configuring/Master-Layout/ for more
	master = {
		new_status = "master",
	},
	-- https://wiki.hyprland.org/Configuring/Variables/#misc
	misc = {
		force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
	},
	--############
	--## INPUT ###
	--############
	-- https://wiki.hyprland.org/Configuring/Variables/#input
	input = {
		kb_layout = "gb",
		kb_variant = "",
		kb_model = "",
		kb_options = "caps:escape",
		kb_rules = "",
		follow_mouse = 2, -- 0 = no follow, 1 = follow mouse, 2 = scroll follows mouse
		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
		touchpad = {
			natural_scroll = false,
		},
		emulate_discrete_scroll = 0,
		repeat_delay = 200,
		repeat_rate = 50,
	},
	-- https://wiki.hyprland.org/Configuring/Variables/#gestures
	-- Example per-device config
	-- See https://wiki.hyprland.org/Configuring/Keywords/#per-device-input-configs for more
	cursor = {
		-- Returns the cursor to the previous position when the window was focused
		persistent_warps = true,
	},
	--################
	--## ECOSYSTEM ###
	--################
	-- See https://wiki.hyprland.org/Configuring/Variables/#ecosystem
	ecosystem = {
		-- Disable the donation popup
		no_donation_nag = true,
	},
	--##################
	--## KEYBINDINGS ###
	--##################
	-- See https://wiki.hyprland.org/Configuring/Keywords/
	-- Example binds, see https://wiki.hyprland.org/Configuring/Binds/ for more
	-- bind = $mainMod, O, togglesplit, # dwindle
	-- Create a new workspace
	-- Move focus with mainMod + arrow keys
	-- Move windows with mainMod + SHIFT + arrow keys
	-- Resize windows with mainMod + CTRL + arrow keys
	-- Switch workspaces with mainMod + [0-9]
	-- Move active window to a workspace with mainMod + SHIFT + [0-9]
	-- Example special workspace (scratchpad)
	-- bind = $mainMod, S, togglespecialworkspace, magic
	-- bind = $mainMod SHIFT, S, movetoworkspace, special:magic
	-- Scroll through existing workspaces with mainMod + scroll
	-- bind = $mainMod, mouse_down, workspace, e+1
	-- bind = $mainMod, mouse_up, workspace, e-1
	-- Move/resize windows with mainMod + LMB/RMB and dragging
	-- Laptop multimedia keys for volume and LCD brightness
	-- Requires playerctl
	-- Hyprshot
	--#############################
	--## WINDOWS AND WORKSPACES ###
	--#############################
	-- See https://wiki.hyprland.org/Configuring/Window-Rules/ for more
	-- See https://wiki.hyprland.org/Configuring/Workspace-Rules/ for workspace rules
	-- Hyprland-run windowrule
	-- Float networkmanager applet
	-- Float sushi app
	-- Float pavucontrol
})

hl.on("hyprland.start", function()
	hl.exec_cmd('tmux setenv -g HYPRLAND_INSTANCE_SIGNATURE "' .. os.getenv("HYPRLAND_INSTANCE_SIGNATURE") .. '"')
end)
