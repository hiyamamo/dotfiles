#!/bin/bash
# Claude Code 通知スクリプト（WezTerm 対応）

# PATH設定（hook実行環境ではPATHが制限されるため）
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# stdin から JSON を読み取り
INPUT=$(cat)

TYPE=$(echo "$INPUT" | jq -r '.notification_type // .hook_event_name // "unknown"')
CWD=$(echo "$INPUT" | jq -r '.cwd // ""')
MESSAGE=$(echo "$INPUT" | jq -r '.message // ""')

# idle_prompt は通知しない
if [ "$TYPE" = "idle_prompt" ]; then
  exit 0
fi

# 通知メッセージを設定（message フィールドがあればそれを使用）
if [ -n "$MESSAGE" ]; then
  MSG="$MESSAGE"
else
  case "$TYPE" in
    permission_prompt) MSG="許可が必要です" ;;
    tool_permission_prompt) MSG="ツール実行の許可が必要です" ;;
    user_question_prompt) MSG="質問があります" ;;
    Stop) MSG="タスクが完了しました" ;;
    *) MSG="通知" ;;
  esac
fi

# WezTerm ペインIDを一時ファイルに保存
# 環境変数 WEZTERM_PANE から現在のペインIDを取得
WEZTERM_INFO_FILE="/tmp/claude-wezterm-info"
if [ -n "$WEZTERM_PANE" ]; then
  echo "$WEZTERM_PANE" > "$WEZTERM_INFO_FILE"
else
  # デバッグ: 環境変数が設定されていない場合のログ
  echo "WEZTERM_PANE not set" > "$WEZTERM_INFO_FILE.log"
fi

# 通知を送信（クリック時に focus スクリプトを実行）
terminal-notifier \
  -title "Claude Code" \
  -subtitle "${CWD##*/}" \
  -message "$MSG" \
  -sound Hero \
  -group "claudecode" \
  -execute "/Users/hiroki-yamamoto/.claude/hooks/focus-wezterm-pane.sh"

exit 0
