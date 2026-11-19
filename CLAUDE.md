# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

chezmoi で管理する dotfiles リポジトリ。macOS と WSL2 (Ubuntu) の両環境に対応。

## Commands

`ch` は `chezmoi` のエイリアス。

```bash
# 変更をホームディレクトリに適用
chezmoi apply

# 差分を確認（適用前のプレビュー）
chezmoi diff

# 特定ファイルのみ適用
chezmoi apply ~/.gitconfig

# ホームの変更を chezmoi に取り込む
chezmoi re-add ~/.zshrc
```

## File Naming Conventions

chezmoi は特殊なファイル名プレフィックスを使用する:

| Prefix | 意味 |
|--------|------|
| `dot_` | `.` に変換（例: `dot_zshrc` → `.zshrc`） |
| `.tmpl` | Go テンプレートとして処理 |
| `run_after_` | chezmoi apply 後に実行されるスクリプト |

## Template Variables

`.tmpl` ファイルで使用可能な主な変数:

```go
{{ .chezmoi.os }}              // "darwin" or "linux"
{{ .chezmoi.homeDir }}         // ホームディレクトリパス
{{ .chezmoi.kernel.osrelease }} // カーネル情報（WSL判定に使用）
```

### WSL 判定パターン

```go
{{- if eq .chezmoi.os "linux" }}
{{- if contains "microsoft" (lower .chezmoi.kernel.osrelease) }}
  // WSL 専用の設定
{{- end }}
{{- end }}
```

## Architecture

```
dot_config/
├── nvim/          # Neovim 設定（lua ベース、lazy.nvim）
└── wezterm/       # WezTerm ターミナル設定
dot_claude/        # Claude Code のグローバル設定（~/.claude/ にデプロイ）
dot_zshrc.tmpl     # zsh 設定（OS別テンプレート）
dot_gitconfig.tmpl # git 設定（macOS のみ署名有効）
run_after_*.sh     # apply 後フック（WSL→Windows 同期など）
```

## Notes

- wezterm 設定は WSL 側で編集後、`run_after_sync-wezterm-to-windows.sh` が Windows 側に自動コピー
- keyhac 設定も同様に `run_after_sync-keyhac-to-windows.sh` で Windows 側に自動コピー
- WezTerm は設定ファイルの変更を自動検知して再読み込みする（手動リロード不要）
- `dot_claude/CLAUDE.md` はユーザーのグローバル Claude Code 設定（このファイルとは別）

## 環境固有の設定

このリポジトリは public なので、勤務先や特定マシンに依存する設定はコミットせず、chezmoi 管理外のローカルファイルに置く。

| 対象 | 置き場所 |
|------|---------|
| zsh | `~/.zshrc.local` |
| git | `~/.gitconfig.local`（include される） |
| mise（tools・env・settings） | `~/.config/mise/conf.d/*.toml` |
| Claude Code のルール | `~/.claude/rules/local-*.md` |

ファイルの有無で切り替えたい場合はテンプレートで `stat` を使う（例: mise の pmsec 設定）。

## chezmoi diff とスクリプトの仕様

`chezmoi diff` はデフォルトで `run_after_` などのスクリプトの内容も表示する。これは「apply 時に実行されるスクリプトの内容」であり、ファイルとして配置されることを意味しない（バグではなく仕様）。

スクリプトを diff 出力から除外するには `~/.config/chezmoi/chezmoi.toml` に以下を追加:

```toml
[diff]
exclude = ["scripts"]
```

## Important: chezmoi 管理下のファイル編集

`~/.claude/` 以下のファイルを編集したい場合、直接編集せずに chezmoi ソースディレクトリ内の `dot_claude/` を編集すること。

| 実際のパス | chezmoi ソース |
|-----------|---------------|
| `~/.claude/CLAUDE.md` | `dot_claude/CLAUDE.md` |
| `~/.claude/commands/` | `dot_claude/commands/` |
| `~/.claude/hooks/` | `dot_claude/private_hooks/` |

```bash
# 正しい編集方法
vim ~/.local/share/chezmoi/dot_claude/CLAUDE.md
chezmoi apply

# 間違い: 直接編集すると chezmoi apply で上書きされる
vim ~/.claude/CLAUDE.md  # NG
```
