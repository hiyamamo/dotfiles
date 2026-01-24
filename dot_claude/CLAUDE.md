## Git コミットのルール

### 基本方針

1. ファイルを修正した後、ユーザーが明示的に指示するまで勝手にコミットしない
1. コミットしますか？といちいち聞かない
1. コミットする際は、基本的に `git commit --amend` や `git rebase` を使わない
   - 新しいコミットとして追加する
   - 例外: ユーザーが明示的に amend や rebase を指示した場合のみ

### 理由

- コミット履歴をクリーンに保ちつつ、変更を追跡可能にするため
- リモートとのコミット SHA の不一致を避けるため
- 各変更を独立したコミットとして記録することで、後から振り返りやすくするため

## Neovim IDE 連携 (claudecode.nvim)

ユーザーは Neovim を使用しており、`claudecode.nvim` プラグインによって Claude Code と連携しています。

### 利用可能な MCP ツール

- `mcp__ide__getDiagnostics` - LSP の診断情報（エラー・警告）を取得
  - `uri` パラメータでファイルを指定可能（省略時は開いている全ファイル）

### Claude が認識できる情報

- **現在開いているファイル** - リアルタイムで追跡
- **選択範囲** - ユーザーがビジュアルモードで選択中のテキスト
- **ワークスペース** - 現在の作業ディレクトリ

### ユーザーが使えるコマンド（参考）

| コマンド | 機能 |
|---------|------|
| `:ClaudeCode` | Claude ターミナルの切り替え |
| `:ClaudeCodeSend` | 選択範囲を Claude に送信 |
| `:ClaudeCodeAdd <file>` | ファイルをコンテキストに追加 |
| `:ClaudeCodeDiffAccept/Deny` | diff の承認/拒否 |

### 活用方法

1. **エラー確認**: `getDiagnostics` でファイルのLSPエラーを確認し、修正提案ができる
2. **選択範囲の認識**: ユーザーが選択した箇所について質問されたら、その範囲を認識している
3. **diff 提案**: ファイル変更を提案すると、Neovim 上で diff ビューが開く

### 注意事項

- Claude から明示的にファイルを開くツールはない（`getDiagnostics` のみ）
- ファイルが開くのは diff 提案時や Edit ツール使用時に自動で発生する

## ファイル編集時の注意

### TypeScript/TSX の保存時フォーマット

ファイル保存時に ESLint と Prettier が自動実行され、未使用の import 文が削除される。

そのため TypeScript/TSX ファイルを編集する際は、import 文の追加とその使用箇所を必ず同じ Edit で行うこと。

悪い例:
```typescript
// 1回目の Edit: import だけ追加 → 保存時に削除されてしまう
import { newFunction } from './utils'

// 2回目の Edit: 使用箇所を追加 → import が消えているのでエラー
newFunction()
```

良い例:
```typescript
// 1回の Edit で import と使用箇所を両方追加
import { newFunction } from './utils'

// ... 既存コード ...

newFunction()
```

## 作業ディレクトリのルール

Bash で `cd` を使用して別のディレクトリに移動した場合、作業完了後は必ずプロジェクトルートに戻ること。

```bash
# 例: worktree での作業後
cd .git-worktree/feature-branch
# ... 作業 ...
cd /path/to/project-root  # 作業後に戻る
```

## 一時ファイルの保存場所

ログファイルやデバッグ用の一時ファイルを作成する際は、`/tmp` ではなく `~/tmp/claude/` を使用すること。

- `/tmp` はプロジェクトルート外で Read 権限が付与されていない
- `~/tmp/claude/` は Read/Edit/Write 権限がグローバルで許可されている


## コマンドルール
findコマンドはユーザーの承認が必ず必要となるので、できるだけ代替コマンドを利用する。

## Obsidian Vault の参照

「obsidianを確認」「vaultを見て」などと言われた場合:
- 参照先: ~/obsidian-vault/local
- daily-notes, 調査メモ, プロジェクトドキュメントが格納されている
- 保存には /obsidian または /daily-notes コマンドを使用
