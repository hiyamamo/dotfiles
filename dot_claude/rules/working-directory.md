# 作業ディレクトリのルール

## Bash で `cd` を使用して別のディレクトリに移動した場合、作業完了後は必ずプロジェクトルートに戻ること。

```bash
# 例: worktree での作業後
cd .git-worktree/feature-branch
# ... 作業 ...
cd /path/to/project-root  # 作業後に戻る
```

## CWD配下のディレクトリ作業時は絶対パスではなく相対パスを使うこと

```bash
# Bad
mkdir -p /Users/hiroki-yamamoto/.local/share/chezmoi/dot_claude/rules

# Good
mkdir -p ./dot_claude/rules
```
