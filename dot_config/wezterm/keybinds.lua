local wezterm = require("wezterm")

local M = {}

function M.apply(config)
  -- Leader key (Ctrl+a like tmux)
  config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

  -- Key bindings (tmux-like)
  config.keys = {
    -- Shift+Enter for newline (Claude Code support)
    { key = "Enter", mods = "SHIFT", action = wezterm.action.SendString("\x1b[13;2u") },

    -- Send Ctrl+a to terminal with Leader + Ctrl+a
    { key = "a", mods = "LEADER|CTRL", action = wezterm.action.SendKey({ key = "a", mods = "CTRL" }) },

    -- Pane splitting (tmux-pain-control style)
    { key = "|", mods = "LEADER|SHIFT", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { key = "-", mods = "LEADER", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },

    -- Pane navigation (vim-style)
    { key = "h", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Left") },
    { key = "j", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Down") },
    { key = "k", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Up") },
    { key = "l", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Right") },

    -- Pane resizing (tmux-like: Leader + Shift + H/J/K/L, then repeat with Shift + H/J/K/L)
    { key = "H", mods = "LEADER|SHIFT", action = wezterm.action.Multiple({
      wezterm.action.AdjustPaneSize({ "Left", 5 }),
      wezterm.action.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},
    { key = "J", mods = "LEADER|SHIFT", action = wezterm.action.Multiple({
      wezterm.action.AdjustPaneSize({ "Down", 5 }),
      wezterm.action.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},
    { key = "K", mods = "LEADER|SHIFT", action = wezterm.action.Multiple({
      wezterm.action.AdjustPaneSize({ "Up", 5 }),
      wezterm.action.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},
    { key = "L", mods = "LEADER|SHIFT", action = wezterm.action.Multiple({
      wezterm.action.AdjustPaneSize({ "Right", 5 }),
      wezterm.action.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},

    -- Tab management
    { key = "c", mods = "LEADER", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
    { key = "n", mods = "LEADER", action = wezterm.action.ActivateTabRelative(1) },
    { key = "p", mods = "LEADER", action = wezterm.action.ActivateTabRelative(-1) },

    -- Tab switching by number
    { key = "1", mods = "LEADER", action = wezterm.action.ActivateTab(0) },
    { key = "2", mods = "LEADER", action = wezterm.action.ActivateTab(1) },
    { key = "3", mods = "LEADER", action = wezterm.action.ActivateTab(2) },
    { key = "4", mods = "LEADER", action = wezterm.action.ActivateTab(3) },
    { key = "5", mods = "LEADER", action = wezterm.action.ActivateTab(4) },
    { key = "6", mods = "LEADER", action = wezterm.action.ActivateTab(5) },
    { key = "7", mods = "LEADER", action = wezterm.action.ActivateTab(6) },
    { key = "8", mods = "LEADER", action = wezterm.action.ActivateTab(7) },
    { key = "9", mods = "LEADER", action = wezterm.action.ActivateTab(8) },

    -- Pane management
    { key = "x", mods = "LEADER", action = wezterm.action.CloseCurrentPane({ confirm = true }) },
    { key = "z", mods = "LEADER", action = wezterm.action.TogglePaneZoomState },
  }

  -- Key tables (for repeatable actions like pane resizing)
  config.key_tables = {
    resize_pane = {
      { key = "h", action = wezterm.action.AdjustPaneSize({ "Left", 5 }) },
      { key = "j", action = wezterm.action.AdjustPaneSize({ "Down", 5 }) },
      { key = "k", action = wezterm.action.AdjustPaneSize({ "Up", 5 }) },
      { key = "l", action = wezterm.action.AdjustPaneSize({ "Right", 5 }) },
      { key = "H", mods = "SHIFT", action = wezterm.action.AdjustPaneSize({ "Left", 5 }) },
      { key = "J", mods = "SHIFT", action = wezterm.action.AdjustPaneSize({ "Down", 5 }) },
      { key = "K", mods = "SHIFT", action = wezterm.action.AdjustPaneSize({ "Up", 5 }) },
      { key = "L", mods = "SHIFT", action = wezterm.action.AdjustPaneSize({ "Right", 5 }) },
      { key = "Escape", action = "PopKeyTable" },
      { key = "Enter", action = "PopKeyTable" },
    },
  }

  -- Cmd+Click to open URLs
  config.mouse_bindings = {
    {
      event = { Up = { streak = 1, button = "Left" } },
      mods = "CMD",
      action = wezterm.action.OpenLinkAtMouseCursor,
    },
  }
end

return M
