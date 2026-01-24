#!/bin/bash
# Claude Code 通知スクリプト（tmux + iTerm2 対応）

# PATH設定（hook実行環境ではPATHが制限されるため）
export PATH="/Users/hiroki-yamamoto/.local/share/mise/installs/ruby/3.3.5/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# stdin から JSON を読み取り
INPUT=$(cat)
TYPE=$(echo "$INPUT" | jq -r '.notification_type // "unknown"')
CWD=$(echo "$INPUT" | jq -r '.cwd // ""')

# idle_prompt（しばらく入力がないときのアイドル通知）は通知しない
if [ "$TYPE" = "idle_prompt" ]; then
  exit 0
fi

# 通知メッセージを設定
case "$TYPE" in
  permission_prompt) MSG="許可が必要です" ;;
  tool_permission_prompt) MSG="ツール実行の許可が必要です" ;;
  user_question_prompt) MSG="質問があります" ;;
  idle_prompt) MSG="入力を待っています" ;;
  stop) MSG="タスクが完了しました" ;;
  *) MSG="通知" ;;
esac

# tmux ソケットを取得
TMUX_SOCKET=$(echo "$TMUX" | cut -d',' -f1)

# Claude Code のプロセス ID から、実行されている tmux ペインを特定
# hooks は Claude Code の子プロセスとして実行されるので、PPID を辿る
CLAUDE_PID=$PPID
PANE_INFO=""

# 各ペインの pane_pid を確認して、Claude Code が実行されているペインを見つける
while read -r pane_pid session window pane_id; do
  # Claude Code の PID がこのペインの子孫プロセスかチェック
  if pgrep -P "$pane_pid" | grep -q "^${CLAUDE_PID}$" 2>/dev/null || [ "$pane_pid" = "$CLAUDE_PID" ]; then
    PANE_INFO="$session $window $pane_id"
    break
  fi
  # または、PPID を辿ってペインのシェルを見つける
  current_pid=$CLAUDE_PID
  while [ "$current_pid" != "1" ] && [ -n "$current_pid" ]; do
    if [ "$current_pid" = "$pane_pid" ]; then
      PANE_INFO="$session $window $pane_id"
      break 2
    fi
    current_pid=$(ps -o ppid= -p "$current_pid" 2>/dev/null | tr -d ' ')
  done
done < <(tmux -S "$TMUX_SOCKET" list-panes -a -F '#{pane_pid} #{session_name} #{window_index} #{pane_id}' 2>/dev/null)

# デバッグログ
echo "CLAUDE_PID=$CLAUDE_PID PANE_INFO=$PANE_INFO" > /tmp/claude-notification-env.log

# tmux 情報を一時ファイルに保存
TMUX_INFO_FILE="/tmp/claude-tmux-info"
if [ -n "$PANE_INFO" ]; then
  echo "$PANE_INFO" | awk '{print $1}' > "$TMUX_INFO_FILE"
  echo "$PANE_INFO" | awk '{print $2}' >> "$TMUX_INFO_FILE"
  echo "$PANE_INFO" | awk '{print $3}' >> "$TMUX_INFO_FILE"
else
  # フォールバック: 現在のペイン情報を使用
  tmux display-message -p '#S' > "$TMUX_INFO_FILE" 2>/dev/null
  tmux display-message -p '#{window_index}' >> "$TMUX_INFO_FILE" 2>/dev/null
  tmux display-message -p '#{pane_id}' >> "$TMUX_INFO_FILE" 2>/dev/null
fi
echo "$TMUX_SOCKET" >> "$TMUX_INFO_FILE"

# 通知を送信（クリック時に focus スクリプトを実行）
terminal-notifier \
  -title "Claude Code" \
  -subtitle "${CWD##*/}" \
  -message "$MSG" \
  -sound Hero \
  -group "claudecode" \
  -execute "/Users/hiroki-yamamoto/.claude/hooks/focus-tmux-pane.sh"

exit 0
