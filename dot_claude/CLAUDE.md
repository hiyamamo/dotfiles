# グローバル Claude Code 設定
## Obsidian Vault

「obsidianを確認」「vaultを見て」などと言われた場合:
- 参照先: ~/obsidian-vault/local
- daily-notes, 調査メモ, プロジェクトドキュメントが格納されている
- 保存には /obsidian または /daily-notes コマンドを使用

## 詰まったらまず wiki

環境・ツール系のエラーで詰まったら、調査を始める前に `~/wiki/index.md` を確認する。
過去に踏んだ問題の教訓が `concepts/` に蒸留されている（mise / zsh / eza / git push /
Cloudflare / X API / Steam API など）。該当ページがあればそれに従い、無ければ通常どおり
調査する。新しく得た教訓は /wiki スキルで wiki に還元する。

## ブランチ運用

- ブランチを切って作業するときは、基本的に git worktree を作ってそこで作業する。メインの作業ツリーは default branch のまま保つ
- worktree では `.tool-versions` が mise 未 trust だと gh ラッパーが落ちる (`exec: : not found`)。作成直後に `mise trust` する

## Tidy First

- 機能追加の前に、これから触る箇所の既存コードを整頓してから入る。整頓は「次の機能追加を楽にする」範囲に留める
- リファクタリング案が出たら後続 PR に回さず、機能追加より先に別 PR として出す。機能追加の PR はその上に積む
- 構造の変更と振る舞いの変更は混ぜない。整頓 PR は振る舞いを変えず、機能追加 PR には整頓を入れない
