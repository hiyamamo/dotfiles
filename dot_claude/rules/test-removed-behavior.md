# 消した挙動をテストしない

「以前はやっていたが、やらなくなったこと」を assert するテストを書かないこと。

リファクタリングや方式変更で処理を消したあと、「消したものが復活しないこと」を確かめるテストを足したくなるが、これは書かない。

## 理由

- テストは「今のコードが何をするか」を書くもので、「過去に何をしていたか」を書くものではない
- 読む人には何のためのテストか分からず、「何かを消した痕跡か？」と調査コストを生む
- 消した処理の数だけ増え続け、消えるきっかけが無い
- 設計過程での選択肢（A 方式か B 方式か）は、決まったあとに検証すべきことではない

## 悪い例

```ruby
# 2 パス生成をやめたので、計測用のビューポート操作が残っていないことを確かめる
it 'ページのビューポートを触らないこと' do
  render

  expect(calls.map(&:first)).not_to include('Emulation.setDeviceMetricsOverride')
end

# エラーの読み替えをやめたので、読み替えられないことを確かめる
it 'Chrome が見つからない旨のエラーに読み替えないこと' do
  expect { render }.to raise_error(Errno::ENOENT)
end

# 1 パス生成にしたので、2 回描画していないことを確かめる
it '1 回の描画で PDF にすること' do
  render

  expect(page).to have_received(:pdf).once
end
```

## 良い例

今のコードが満たすべき仕様を、肯定形で書く。

```ruby
it 'printToPDF を所定のオプションだけで呼ぶこと' do
  render

  expect(page).to have_received(:pdf).
    with(encoding: :binary, prefer_css_page_size: true, print_background: true)
end
```

## 例外

否定形でも、それ自体が仕様として要求されているものは書いてよい。「消した痕跡」ではなく「今の仕様」だから。

```ruby
it '許可していないスキームのリクエストを遮断すること' do
  expect(request).to have_received(:abort)
end
```
