#!/bin/bash
# tmux ペインにフォーカスするスクリプト（iTerm2 用）

# PATH を明示的に設定（-execute 環境では PATH が制限されるため）
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

TMUX_INFO_FILE="/tmp/claude-tmux-info"

# iTerm2 をアクティブに（最初に実行）
osascript -e 'tell application "iTerm2" to activate'

if [ -f "$TMUX_INFO_FILE" ]; then
  SESSION=$(sed -n '1p' "$TMUX_INFO_FILE")
  WINDOW=$(sed -n '2p' "$TMUX_INFO_FILE")
  PANE_ID=$(sed -n '3p' "$TMUX_INFO_FILE")
  SOCKET=$(sed -n '4p' "$TMUX_INFO_FILE")

  # tmux で全クライアントに対してセッション・ウィンドウ・ペインを切り替え
  if [ -n "$SOCKET" ] && [ -n "$SESSION" ]; then
    # 全クライアントを列挙して switch-client を実行
    for client in $(tmux -S "$SOCKET" list-clients -F '#{client_tty}' 2>/dev/null); do
      tmux -S "$SOCKET" switch-client -c "$client" -t "$SESSION" 2>/dev/null
    done

    # window（タブ）を選択
    if [ -n "$WINDOW" ]; then
      tmux -S "$SOCKET" select-window -t "$SESSION:$WINDOW" 2>/dev/null
    fi

    # pane を選択
    if [ -n "$PANE_ID" ]; then
      tmux -S "$SOCKET" select-pane -t "$PANE_ID" 2>/dev/null
    fi
  fi
fi
