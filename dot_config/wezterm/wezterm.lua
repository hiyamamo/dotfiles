local wezterm = require("wezterm")
local keybinds = require("keybinds")
local config = wezterm.config_builder()

-- Renderer (WebGpu or OpenGL - try switching if display issues occur)
config.front_end = "Software"

-- Color scheme
config.color_scheme = "Catppuccin Frappe"


-- Font settings (matching iTerm2)
config.font = wezterm.font("JetBrains Mono", { weight = "Regular" })
config.font_size = 14.0
config.harfbuzz_features = { "calt=0", "clig=0", "liga=0" } -- disable ligatures

-- Window settings
config.window_decorations = "TITLE | RESIZE"
config.scrollback_lines = 10000
config.window_padding = {
  left = 2,
  right = 2,
  top = 2,
  bottom = 2,
}

-- Notifications
config.audible_bell = "Disabled"
config.visual_bell = {
  fade_in_duration_ms = 75,
  fade_out_duration_ms = 75,
  target = "CursorColor",
}

-- Tab bar
config.tab_bar_at_bottom = true
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.window_frame = {
  font_size = 16.0,
}

-- Keybindings (leader, keys, key_tables, mouse_bindings)
keybinds.apply(config)

config.window_background_opacity = 0.9
config.macos_window_background_blur = 20

return config
