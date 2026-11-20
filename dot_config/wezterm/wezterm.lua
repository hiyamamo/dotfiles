local wezterm = require("wezterm")
local keybinds = require("keybinds")
local config = wezterm.config_builder()

-- WSL domain configuration (Windows only)
if wezterm.target_triple:find("windows") then
  local wsl_domains = wezterm.default_wsl_domains()
  for _, dom in ipairs(wsl_domains) do
    dom.default_cwd = "~"
  end
  config.wsl_domains = wsl_domains
  config.default_domain = "WSL:Ubuntu"
end

-- Renderer (defaults to WebGpu, try "Software" or "OpenGL" if display issues occur)

-- Color scheme
config.color_scheme = "Catppuccin Frappe"


-- Font settings (matching iTerm2)
config.font = wezterm.font_with_fallback({
  { family = "JetBrainsMono Nerd Font", weight = "Regular" },
  { family = "HackGen" },
  { family = "Hiragino Kaku Gothic ProN" }, -- macOS fallback
  { family = "Yu Gothic" }, -- Windows fallback
})
config.font_size = 15.0
config.harfbuzz_features = { "calt=0", "clig=0", "liga=0" } -- disable ligatures

-- IME 入力を有効化（デフォルト値だが意図を明示）
-- 表示が乱れる場合は ime_preedit_rendering = "System" を試す
config.use_ime = true
config.debug_key_events = true -- TODO: Ctrl+] 調査用、解決したら削除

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
config.audible_bell = "SystemBeep"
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

-- Hyperlink rules (URL 検出: ホバーで下線表示 & CMD+Click で開く対象)
config.hyperlink_rules = wezterm.default_hyperlink_rules()

-- Keybindings (leader, keys, key_tables, mouse_bindings)
keybinds.apply(config)

-- Windows (WSL) では透過させない
if wezterm.target_triple:find("windows") then
  config.window_background_opacity = 1.0
else
  config.window_background_opacity = 0.9
  config.macos_window_background_blur = 20
end

return config
