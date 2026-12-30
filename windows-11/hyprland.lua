-- Windows 11 theme for Omarchy 4 — look & feel + Windows keyboard shortcuts.
--
-- Omarchy loads this file after its defaults every time the theme is applied,
-- so these shortcuts only exist while "Windows 11" is the active theme.
-- Switching to another theme restores Omarchy's normal bindings.
-- Your own ~/.config/hypr/bindings.lua still loads after this and wins.
--
-- Every call is wrapped in pcall so one unsupported key or option can never
-- stop the rest of your Hyprland config from loading.

local function safe(fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then
    print("[windows-11 theme] skipped: " .. tostring(err))
  end
end

local function bind(keys, description, dispatcher, options)
  safe(o.rebind, keys, description, dispatcher, options)
end

local theme_bin = (os.getenv("HOME") or "") .. "/.local/state/omarchy/current/theme/bin"
local function script(name, args)
  return "bash " .. theme_bin .. "/" .. name .. (args and (" " .. args) or "")
end

-- ---------------------------------------------------------------------------
-- Look & feel: 8px rounded corners, thin border, soft shadow, acrylic blur,
-- snappy Fluent-style motion.
-- ---------------------------------------------------------------------------

local active_border_color = "rgba(60cdff66)"
local inactive_border_color = "rgba(ffffff14)"

safe(hl.config, {
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 1,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    rounding = 8,
    shadow = {
      enabled = true,
      range = 18,
      render_power = 3,
      color = "rgba(00000080)",
      color_inactive = "rgba(00000050)",
    },
  },
})

safe(hl.config, {
  decoration = {
    blur = {
      enabled = true,
      size = 8,
      passes = 2,
    },
  },
})

safe(hl.curve, "fluentDecel", { type = "bezier", points = { { 0.1, 0.9 }, { 0.2, 1.0 } } })
safe(hl.curve, "fluentAccel", { type = "bezier", points = { { 0.7, 0.0 }, { 1.0, 0.5 } } })
safe(hl.animation, { leaf = "windowsIn", enabled = true, speed = 3, bezier = "fluentDecel", style = "popin 90%" })
safe(hl.animation, { leaf = "windowsOut", enabled = true, speed = 2, bezier = "fluentAccel", style = "popin 90%" })
safe(hl.animation, { leaf = "windowsMove", enabled = true, speed = 3, bezier = "fluentDecel" })
safe(hl.animation, { leaf = "workspaces", enabled = true, speed = 3.5, bezier = "fluentDecel", style = "slide" })

-- ---------------------------------------------------------------------------
-- Windows title bars: minimize / maximize / close on every window (hyprbars)
-- ---------------------------------------------------------------------------

local hyprbars = hl.plugin and hl.plugin.hyprbars
if hyprbars and type(hyprbars.add_button) == "function" then
  safe(hl.config, {
    plugin = {
      hyprbars = {
        enabled = true,
        bar_height = 32,
        bar_color = "rgb(202020)",
        ["col.text"] = "rgb(ffffff)",
        bar_text_size = 10,
        bar_text_font = "Segoe UI, Noto Sans, CaskaydiaMono Nerd Font",
        bar_text_align = "left",
        bar_buttons_alignment = "right",
        bar_padding = 12,
        bar_button_padding = 14,
        bar_part_of_window = true,
        bar_precedence_over_border = true,
        bar_blur = false,
        inactive_button_color = "rgba(00000000)",
        on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
      },
    },
  })

  -- Buttons are added right-to-left, so this reads (on screen): minimize, maximize, close.
  safe(hyprbars.add_button, {
    bg_color = "rgba(00000000)",
    fg_color = "rgb(ffffff)",
    size = 16,
    icon = "\u{eab8}", -- close  (codicon chrome-close)
    action = [[hyprctl dispatch 'hl.dsp.window.close()']],
  })
  safe(hyprbars.add_button, {
    bg_color = "rgba(00000000)",
    fg_color = "rgb(ffffff)",
    size = 16,
    icon = "\u{eab9}", -- maximize (codicon chrome-maximize)
    action = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
  })
  safe(hyprbars.add_button, {
    bg_color = "rgba(00000000)",
    fg_color = "rgb(ffffff)",
    size = 16,
    icon = "\u{eaba}", -- minimize (codicon chrome-minimize)
    action = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']],
  })
else
  -- Plugin not loaded yet this session: load it once, then Hyprland reloads this file.
  safe(hl.exec_cmd, script("win11-load-titlebars"))
end

-- ---------------------------------------------------------------------------
-- Windows 11 keyboard shortcuts
-- ---------------------------------------------------------------------------

-- Start menu / search / run (Windows 11 Start menu plugin, falls back to the Omarchy launcher)
local start_menu = [[omarchy-shell shell toggle win11.start '{}' || omarchy-menu apps]]
bind("SUPER + SUPER_L", "Start menu (tap Win)", start_menu, { release = true })
bind("CTRL + ESCAPE", "Start menu", start_menu)
bind("SUPER + S", "Search (Start menu)", start_menu)
bind("SUPER + Q", "Search (Start menu)", start_menu)
bind("SUPER + R", "Run", { menu = "apps" })

-- Power-user menu, Settings, Quick Settings, Notifications, Widgets
bind("SUPER + X", "Quick Link menu (Omarchy menu)", { menu = "root" })
bind("SUPER + I", "Settings (Omarchy menu)", { menu = "root" })
bind("SUPER + A", "Quick Settings", { menu = "toggle" })
bind("SUPER + N", "Notification center", { ipc = "notifications.showHistory" })
bind("SUPER + W", "Widgets (calendar)", { panel = "omarchy.clock" })
bind("SUPER + ALT + D", "Date and time", { panel = "omarchy.clock" })
bind("SUPER + P", "Project / display settings", { panel = "omarchy.monitor" })
bind("SUPER + Pause", "System info (About)", "omarchy-launch-about")
bind("SUPER + F1", "Help: keyboard shortcuts", "omarchy-menu-keybindings")

-- Apps
bind("SUPER + E", "File Explorer", { omarchy = "nautilus" })
bind("CTRL + SHIFT + ESCAPE", "Task Manager", { tui = "btop" })
bind("SUPER + C", "Copilot", { webapp = "https://copilot.microsoft.com/" })

-- Security screen, lock
bind("CTRL + ALT + DELETE", "Security options (lock / sign out / power)", { menu = "system" })
bind("SUPER + L", "Lock PC", "omarchy-system-lock")

-- Windows
bind("ALT + F4", "Close app", hl.dsp.window.close())
bind("SUPER + UP", "Maximize window", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + DOWN", "Minimize window", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
bind("SUPER + SHIFT + M", "Restore minimized windows", hl.dsp.workspace.toggle_special("minimized"))
bind("SUPER + LEFT", "Snap window left", hl.dsp.window.swap({ direction = "l" }))
bind("SUPER + RIGHT", "Snap window right", hl.dsp.window.swap({ direction = "r" }))
bind("SUPER + SHIFT + LEFT", "Move window to left monitor", script("win11-move-to-monitor", "l"))
bind("SUPER + SHIFT + RIGHT", "Move window to right monitor", script("win11-move-to-monitor", "r"))
bind("SUPER + Z", "Snap layouts (toggle layout)", "omarchy-hyprland-workspace-layout-toggle")
bind("SUPER + D", "Show desktop", script("win11-show-desktop"))
bind("SUPER + M", "Minimize all (show desktop)", script("win11-show-desktop"))

-- Directional focus moves here, since Win+Arrows now snap like Windows
bind("SUPER + CTRL + SHIFT + LEFT", "Focus left window", hl.dsp.focus({ direction = "l" }))
bind("SUPER + CTRL + SHIFT + RIGHT", "Focus right window", hl.dsp.focus({ direction = "r" }))
bind("SUPER + CTRL + SHIFT + UP", "Focus window above", hl.dsp.focus({ direction = "u" }))
bind("SUPER + CTRL + SHIFT + DOWN", "Focus window below", hl.dsp.focus({ direction = "d" }))

-- Virtual desktops (= Hyprland workspaces)
bind("SUPER + CTRL + D", "New virtual desktop", hl.dsp.focus({ workspace = "empty" }))
bind("SUPER + CTRL + LEFT", "Previous virtual desktop", hl.dsp.focus({ workspace = "e-1" }))
bind("SUPER + CTRL + RIGHT", "Next virtual desktop", hl.dsp.focus({ workspace = "e+1" }))

-- Clipboard, emoji, input
bind("SUPER + V", "Clipboard history", { panel = "omarchy.clipboard" })
bind("SUPER + PERIOD", "Emoji panel", { panel = "omarchy.emojis" })
bind("SUPER + semicolon", "Emoji panel", { panel = "omarchy.emojis" })
bind("SUPER + SPACE", "Switch keyboard layout", "hyprctl switchxkblayout all next")
bind("SUPER + ALT + K", "Mute / unmute microphone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
if o.cmd_present("voxtype") then
  bind("SUPER + H", "Voice typing", "voxtype record toggle")
end

-- Screenshots, recording, Game Bar, PowerToys
bind("SUPER + SHIFT + S", "Snipping Tool (region)", "omarchy-capture-screenshot region")
bind("PRINT", "Print Screen (full screen to clipboard)", "omarchy-capture-screenshot fullscreen copy")
bind("SUPER + PRINT", "Screenshot saved to Pictures", "omarchy-capture-screenshot fullscreen save")
bind("SUPER + ALT + R", "Start / stop screen recording", "omarchy-capture-screenrecording --stop-recording || omarchy-menu toggle trigger.capture.screenrecord")
bind("SUPER + G", "Game Bar (capture menu)", { menu = "capture" })
bind("SUPER + SHIFT + C", "PowerToys Color Picker", "pkill hyprpicker || hyprpicker -a")
bind("SUPER + SHIFT + T", "PowerToys Text Extractor (OCR)", "omarchy-capture-text")

-- Magnifier
bind("SUPER + equal", "Magnifier zoom in", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)
bind("SUPER + minus", "Magnifier zoom out", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = math.max(1, zoom - 1) } })
end)
