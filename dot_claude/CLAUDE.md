# グローバル Claude Code 設定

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

## Obsidian Vault

「obsidianを確認」「vaultを見て」などと言われた場合:
- 参照先: ~/obsidian-vault/local
- daily-notes, 調査メモ, プロジェクトドキュメントが格納されている
- 保存には /obsidian または /daily-notes コマンドを使用
