# dotfiles

[chezmoi](https://www.chezmoi.io/) で管理する dotfiles。macOS / WSL2 (Ubuntu) 両対応。

## セットアップ

```bash
# chezmoi インストール後
chezmoi init --apply git@github.com:hiyamamo/dotfiles.git
```

`chezmoi apply` 実行時に以下が自動で行われる:

- 各種 dotfiles の配置
- `apm` CLI のインストール（未インストール時のみ）
- `apm install -g` による Claude Code skills の配置

## Claude Code skills の管理（apm）

Claude Code の skills は [APM (Agent Package Manager)](https://github.com/microsoft/apm) 経由で
[`hiyamamo/agent-skills`](https://github.com/hiyamamo/agent-skills) リポジトリから取得する。

### 構成

```
dot_apm/
├── apm.yml              # → ~/.apm/apm.yml （依存宣言）
└── apm.lock.yaml        # → ~/.apm/apm.lock.yaml （ロックファイル）
run_once_install-apm.sh.tmpl       # apm CLI ブートストラップ
run_onchange_after_apm-install.sh.tmpl  # apm install -g 自動実行
```

`chezmoi apply` で `~/.apm/apm.yml` が更新されるたびに `apm install -g` が走り、
`~/.claude/skills/` 配下に skill が配置される。

### skill を追加・更新する

1. [`hiyamamo/agent-skills`](https://github.com/hiyamamo/agent-skills) に skill (`skills/<name>/SKILL.md`) を追加・編集して push
2. 最新 sha を取得

   ```bash
   git -C path/to/agent-skills rev-parse --short HEAD
   ```

3. `dot_apm/apm.yml` の依存に追記または sha を更新

   ```yaml
   dependencies:
     apm:
       - hiyamamo/agent-skills/skills/<name>#<sha>
   ```

4. 反映

   ```bash
   chezmoi apply
   chezmoi add ~/.apm/apm.lock.yaml   # lockfile を chezmoi に取り込む
   ```

5. chezmoi リポジトリでコミット & push

### skill を削除する

1. `dot_apm/apm.yml` から該当行を削除
2. `chezmoi apply` → `apm install -g` が再実行され不要 skill は除去される
3. `chezmoi add ~/.apm/apm.lock.yaml` で lockfile 更新
4. コミット

### 注意

- `~/.claude/skills/` を直接編集しない（`apm install -g` で上書きされる）
- skill 本体の編集は `agent-skills` リポジトリで行う
- `apm.yml` のバージョンは sha で pin することを推奨（drift 警告回避）

## File Naming Conventions

chezmoi の特殊プレフィックス:

| Prefix | 意味 |
|--------|------|
| `dot_` | `.` に変換（例: `dot_zshrc` → `.zshrc`） |
| `.tmpl` | Go テンプレートとして処理 |
| `run_once_` | 一度だけ実行するスクリプト |
| `run_onchange_` | 内容が変わったときに実行 |
| `run_after_` | apply 後に毎回実行 |

## よく使うコマンド

```bash
chezmoi apply              # 変更を適用
chezmoi diff               # 適用前のプレビュー
chezmoi re-add ~/.zshrc    # ホームの変更を取り込む
chezmoi cd                 # ソースディレクトリへ移動
```
