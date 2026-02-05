---
description: Jiraチケットから開発を開始する（ブランチ作成 → 実行計画）
argument-hint: <JIRA-TICKET-ID>
allowed-tools:
  - mcp__jira__get_issue
  - mcp__jira__search_issues
  - Bash(git checkout:*)
  - Bash(git branch:*)
  - Bash(git rev-parse:*)
  - Bash(git remote:*)
  - Bash(git fetch:*)
  - Bash(scripts/fetch-jira-issue.sh:*)
  - Glob
  - AskUserQuestion
  - EnterPlanMode
---

# 概要

Jira チケットの内容を取得・確認し、適切なブランチを作成して、planモードで実行計画を立てるまでの開発開始ワークフロー。

# ワークフロー

## Step 1: Jira チケットの取得

1. `$ARGUMENTS` から Jira チケット ID を取得する（例: `PROJ-123`）
2. チケット情報の取得方法を決定:
   - Glob で `scripts/fetch-jira-issue.sh` の存在を確認
   - **存在する場合**: `scripts/fetch-jira-issue.sh {TICKET_ID}` を実行して取得
   - **存在しない場合**: `mcp__jira__get_issue` で取得
3. チケットの以下の情報をユーザーに表示:
   - タイトル
   - ステータス
   - 説明（概要）
   - 受け入れ基準（あれば）
   - 関連チケット（あれば）

## Step 2: ベースブランチの確認

1. 現在のブランチを `git rev-parse --abbrev-ref HEAD` で取得
2. **現在のブランチが `main` または `master` の場合**: そのままベースブランチとして使用
3. **それ以外の場合**: AskUserQuestion でユーザーに確認する
   - 選択肢:
     - 「現在のブランチ（{branch_name}）をベースにする」
     - 「main/master からブランチを切る」

## Step 3: ブランチの作成

1. チケット ID とタイトルからブランチ名を生成:
   - フォーマット: `{ticket-id}-{短い説明}` （すべて小文字、スペースはハイフン）
   - 例: `PROJ-123` + "ユーザー認証の改善" → `PROJ-123-improve-user-auth`
   - 説明部分は英語に変換し、3〜5単語程度に要約
2. 生成したブランチ名をユーザーに提示し、AskUserQuestion で確認:
   - 選択肢:
     - 「この名前でOK（{生成したブランチ名}）」
     - 「自分で指定する」（Other で入力）
3. 確定したブランチ名で `git checkout -b {branch_name}` を実行

## Step 4: Plan モードに入る

1. EnterPlanMode を使用して実行計画モードに遷移
   - チケットの内容を踏まえた実装計画を立てるため

# 注意事項

- チケット ID が `$ARGUMENTS` に含まれていない場合は、AskUserQuestion で入力を求める
- ブランチ名に日本語は使わない
- ベースブランチの確認は、意図しないブランチからの派生を防ぐために重要
