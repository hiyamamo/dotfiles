local wezterm = require("wezterm")
local act = wezterm.action
local resurrect = wezterm.plugin.require("https://github.com/MLFlexer/resurrect.wezterm")

local M = {}

-- Detect Windows environment (WezTerm runs on Windows, connects to WSL)
local is_windows = wezterm.target_triple:find("windows") ~= nil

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

-- Helper: create new workspace with name prompt
local function create_new_workspace()
  return wezterm.action_callback(function(window, pane)
    window:perform_action(
      act.PromptInputLine({
        description = wezterm.format({
          { Foreground = { Color = "#f9e2af" } },
          { Text = "Enter new workspace name: " },
        }),
        action = wezterm.action_callback(function(inner_window, inner_pane, line)
          if line and #line > 0 then
            inner_window:perform_action(
              act.SwitchToWorkspace({ name = line }),
              inner_pane
            )
          end
        end),
      }),
      pane
    )
  end)
end

-- Helper: rename current workspace
local function rename_workspace()
  return wezterm.action_callback(function(window, pane)
    local current = window:active_workspace()
    window:perform_action(
      act.PromptInputLine({
        description = wezterm.format({
          { Foreground = { Color = "#f9e2af" } },
          { Text = "Rename workspace '" .. current .. "' to: " },
        }),
        action = wezterm.action_callback(function(inner_window, inner_pane, line)
          if line and #line > 0 then
            wezterm.mux.rename_workspace(current, line)
          end
        end),
      }),
      pane
    )
  end)
end

function M.apply(config)
  -- Periodic auto-save of workspace state (every 15 minutes by default)
  resurrect.state_manager.periodic_save()

  -- Leader key (Ctrl+q)
  config.leader = { key = "q", mods = "CTRL", timeout_milliseconds = 2000 }

  -- Key bindings (tmux-like)
  config.keys = {
    -- Shift+Enter for newline (Claude Code support)
    -- Alt+Enter (ESC + CR) を送る。tmux の extended-keys に依存しない。
    { key = "Enter", mods = "SHIFT", action = act.SendString("\x1b\r") },

    -- CMD+c: WezTerm 側に選択があればクリップボードへコピー（デフォルト動作）、
    -- なければキーをアプリに透過する。Claude Code 等マウス取得中の TUI では
    -- 選択が TUI 内部にあるため、meta+c (ESC c) として届けて TUI 側のコピーを発火させる。
    {
      key = "c",
      mods = "CMD",
      action = wezterm.action_callback(function(window, pane)
        local sel = window:get_selection_text_for_pane(pane)
        if sel and #sel > 0 then
          window:perform_action(act.CopyTo("Clipboard"), pane)
        else
          window:perform_action(act.SendKey({ key = "c", mods = "ALT" }), pane)
        end
      end),
    },

    -- Send Ctrl+q to terminal with Leader + Ctrl+q
    { key = "q", mods = "LEADER|CTRL", action = act.SendKey({ key = "q", mods = "CTRL" }) },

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
    { key = "<", mods = "LEADER|SHIFT", action = wezterm.action_callback(function(window, pane)
      local tab = window:active_tab()
      local idx = tab:tab_id()
      local tabs = window:mux_window():tabs_with_info()
      for i, t in ipairs(tabs) do
        if t.tab:tab_id() == idx and i > 1 then
          window:perform_action(act.MoveTab(i - 2), pane)
          break
        end
      end
    end) },
    { key = ">", mods = "LEADER|SHIFT", action = wezterm.action_callback(function(window, pane)
      local tab = window:active_tab()
      local idx = tab:tab_id()
      local tabs = window:mux_window():tabs_with_info()
      for i, t in ipairs(tabs) do
        if t.tab:tab_id() == idx and i < #tabs then
          window:perform_action(act.MoveTab(i), pane)
          break
        end
      end
    end) },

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

    -- Workspace management (tmux session-like)
    { key = "s", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "WORKSPACES" }) },
    { key = "w", mods = "LEADER", action = create_new_workspace() },
    { key = "$", mods = "LEADER|SHIFT", action = rename_workspace() },
    { key = "(", mods = "LEADER|SHIFT", action = act.SwitchWorkspaceRelative(-1) },
    { key = ")", mods = "LEADER|SHIFT", action = act.SwitchWorkspaceRelative(1) },

    -- Workspace save/restore (resurrect.wezterm)
    {
      key = "S",
      mods = "LEADER|SHIFT",
      action = wezterm.action_callback(function(_win, _pane)
        resurrect.state_manager.save_state(resurrect.workspace_state.get_workspace_state())
      end),
    },
    {
      key = "R",
      mods = "LEADER|SHIFT",
      action = wezterm.action_callback(function(win, pane)
        resurrect.fuzzy_loader.fuzzy_load(win, pane, function(id, _label)
          local type = string.match(id, "^([^/]+)")
          id = string.match(id, "([^/]+)$")
          id = string.match(id, "(.+)%..+$")
          local opts = {
            window = win:mux_window(),
            relative = true,
            restore_text = true,
            on_pane_restore = resurrect.tab_state.default_on_pane_restore,
          }
          if type == "workspace" then
            local state = resurrect.state_manager.load_state(id, "workspace")
            resurrect.workspace_state.restore_workspace(state, opts)
          end
        end)
      end),
    },
    {
      key = "D",
      mods = "LEADER|SHIFT",
      action = wezterm.action_callback(function(win, pane)
        resurrect.fuzzy_loader.fuzzy_load(win, pane, function(id)
          resurrect.state_manager.delete_state(id)
        end, {
          title = "Delete State",
          description = "Select State to Delete and press Enter = accept, Esc = cancel, / = filter",
          fuzzy_description = "Search State to Delete: ",
          is_delete_state = true,
        })
      end),
    },

    -- Pane management
    { key = "x", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
    { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
  }

  -- Windows: Alt+C/V for copy/paste (Mac-like, WezTerm excluded from Keyhac)
  if is_windows then
    table.insert(config.keys, { key = "c", mods = "ALT", action = act.CopyTo("Clipboard") })
    table.insert(config.keys, { key = "v", mods = "ALT", action = act.PasteFrom("Clipboard") })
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

  -- Cmd+Click (mac) / Alt+Click (Windows) to open URLs
  -- Windows では keyhac で CMD 相当を Alt に割り当てているため、リンクも Alt+Click で開く
  -- NOTE: Up イベントだけバインドすると WezTerm のデフォルト Up 動作（選択確定など）と
  -- 競合して意図せず選択が走る。Down も Nop でつぶしておく必要がある。
  -- https://wezfurlong.org/wezterm/config/mouse.html#gotcha-on-binding-an-up-event-only
  local link_mods = { "CMD" }
  if is_windows then
    table.insert(link_mods, "ALT")
  end

  config.mouse_bindings = {}
  for _, mods in ipairs(link_mods) do
    -- mouse_reporting = false: 通常時（シェル等、マウス取得していないアプリ）
    -- mouse_reporting = true: マウス取得中のアプリ（tmux/neovim 等）でも WezTerm 側で処理
    for _, reporting in ipairs({ false, true }) do
      table.insert(config.mouse_bindings, {
        event = { Down = { streak = 1, button = "Left" } },
        mods = mods,
        action = act.Nop,
        mouse_reporting = reporting,
      })
      table.insert(config.mouse_bindings, {
        event = { Up = { streak = 1, button = "Left" } },
        mods = mods,
        action = act.OpenLinkAtMouseCursor,
        mouse_reporting = reporting,
      })
    end
  end
end

return M
