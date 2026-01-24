local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

-- Detect WSL environment
local is_wsl = os.getenv("WSL_DISTRO_NAME") ~= nil

-- Helper: split pane with current directory
local function split_with_cwd(direction)
  return wezterm.action_callback(function(window, pane)
    local cwd = pane:get_current_working_dir()
    local args = { domain = "CurrentPaneDomain" }
    if cwd then
      args.cwd = cwd.file_path
    end
    if direction == "horizontal" then
      window:perform_action(act.SplitHorizontal(args), pane)
    else
      window:perform_action(act.SplitVertical(args), pane)
    end
  end)
end

-- Helper: new tab with current directory
local function spawn_tab_with_cwd()
  return wezterm.action_callback(function(window, pane)
    local cwd = pane:get_current_working_dir()
    local args = { domain = "CurrentPaneDomain" }
    if cwd then
      args.cwd = cwd.file_path
    end
    window:perform_action(act.SpawnTab(args), pane)
  end)
end

-- Helper: Copy or send Ctrl+C (copy only when text is selected)
local function copy_or_interrupt()
  return wezterm.action_callback(function(window, pane)
    local has_selection = window:get_selection_text_for_pane(pane) ~= ""
    if has_selection then
      window:perform_action(act.CopyTo("Clipboard"), pane)
    else
      window:perform_action(act.SendKey({ key = "c", mods = "CTRL" }), pane)
    end
  end)
end

function M.apply(config)
  -- Leader key (Ctrl+a like tmux)
  config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

  -- Key bindings (tmux-like)
  config.keys = {
    -- Shift+Enter for newline (Claude Code support)
    { key = "Enter", mods = "SHIFT", action = act.SendString("\x1b[13;2u") },

    -- Send Ctrl+a to terminal with Leader + Ctrl+a
    { key = "a", mods = "LEADER|CTRL", action = act.SendKey({ key = "a", mods = "CTRL" }) },

    -- Pane splitting (tmux-pain-control style)
    { key = "|", mods = "LEADER|SHIFT", action = split_with_cwd("horizontal") },
    { key = "-", mods = "LEADER", action = split_with_cwd("vertical") },

    -- Pane navigation (vim-style)
    { key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
    { key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
    { key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
    { key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },

    -- Pane resizing (tmux-like: Leader + Shift + H/J/K/L, then repeat with Shift + H/J/K/L)
    { key = "H", mods = "LEADER|SHIFT", action = act.Multiple({
      act.AdjustPaneSize({ "Left", 5 }),
      act.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},
    { key = "J", mods = "LEADER|SHIFT", action = act.Multiple({
      act.AdjustPaneSize({ "Down", 5 }),
      act.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},
    { key = "K", mods = "LEADER|SHIFT", action = act.Multiple({
      act.AdjustPaneSize({ "Up", 5 }),
      act.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},
    { key = "L", mods = "LEADER|SHIFT", action = act.Multiple({
      act.AdjustPaneSize({ "Right", 5 }),
      act.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000 }),
    })},

    -- Tab management
    { key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
    { key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
    { key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },

    -- Tab switching by number
    { key = "1", mods = "LEADER", action = act.ActivateTab(0) },
    { key = "2", mods = "LEADER", action = act.ActivateTab(1) },
    { key = "3", mods = "LEADER", action = act.ActivateTab(2) },
    { key = "4", mods = "LEADER", action = act.ActivateTab(3) },
    { key = "5", mods = "LEADER", action = act.ActivateTab(4) },
    { key = "6", mods = "LEADER", action = act.ActivateTab(5) },
    { key = "7", mods = "LEADER", action = act.ActivateTab(6) },
    { key = "8", mods = "LEADER", action = act.ActivateTab(7) },
    { key = "9", mods = "LEADER", action = act.ActivateTab(8) },

    -- Pane management
    { key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
    { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
  }

  -- WSL: Ctrl+C/V for copy/paste (Windows-style)
  if is_wsl then
    table.insert(config.keys, { key = "c", mods = "CTRL", action = copy_or_interrupt() })
    table.insert(config.keys, { key = "v", mods = "CTRL", action = act.PasteFrom("Clipboard") })
  end

  -- Key tables (for repeatable actions like pane resizing)
  config.key_tables = {
    resize_pane = {
      { key = "h", action = act.AdjustPaneSize({ "Left", 5 }) },
      { key = "j", action = act.AdjustPaneSize({ "Down", 5 }) },
      { key = "k", action = act.AdjustPaneSize({ "Up", 5 }) },
      { key = "l", action = act.AdjustPaneSize({ "Right", 5 }) },
      { key = "H", mods = "SHIFT", action = act.AdjustPaneSize({ "Left", 5 }) },
      { key = "J", mods = "SHIFT", action = act.AdjustPaneSize({ "Down", 5 }) },
      { key = "K", mods = "SHIFT", action = act.AdjustPaneSize({ "Up", 5 }) },
      { key = "L", mods = "SHIFT", action = act.AdjustPaneSize({ "Right", 5 }) },
      { key = "Escape", action = "PopKeyTable" },
      { key = "Enter", action = "PopKeyTable" },
    },
  }

  -- Cmd+Click to open URLs
  config.mouse_bindings = {
    {
      event = { Up = { streak = 1, button = "Left" } },
      mods = "CMD",
      action = act.OpenLinkAtMouseCursor,
    },
  }
end

return M
