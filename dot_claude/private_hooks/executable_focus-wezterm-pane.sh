#!/bin/bash
# WezTerm ペインにフォーカスするスクリプト

# PATH を明示的に設定（-execute 環境では PATH が制限されるため）
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

WEZTERM_INFO_FILE="/tmp/claude-wezterm-info"

# WezTerm をアクティブに（バックグラウンドで並列実行）
osascript -e 'tell application "WezTerm" to activate' &

# ペインをアクティブ化（ファイルが存在する場合）
if [ -f "$WEZTERM_INFO_FILE" ]; then
  PANE_ID=$(<"$WEZTERM_INFO_FILE")
  [ -n "$PANE_ID" ] && wezterm cli activate-pane --pane-id "$PANE_ID" 2>/dev/null
fi

wait
