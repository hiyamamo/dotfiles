# TypeScript/TSX ファイル編集時の注意

ファイル保存時に ESLint と Prettier が自動実行され、未使用の import 文が削除される。

そのため TypeScript/TSX ファイルを編集する際は、import 文の追加とその使用箇所を必ず同じ Edit で行うこと。

## 悪い例

```typescript
// 1回目の Edit: import だけ追加 → 保存時に削除されてしまう
import { newFunction } from './utils'

// 2回目の Edit: 使用箇所を追加 → import が消えているのでエラー
newFunction()
```

## 良い例

```typescript
// 1回の Edit で import と使用箇所を両方追加
import { newFunction } from './utils'

// ... 既存コード ...

newFunction()
```
