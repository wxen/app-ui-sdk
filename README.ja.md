# app-ui-sdk

[English](README.en.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

SwiftUI 向けのチャット UI と持ち運べるテーマ設定です。テーマは JSON データとして端末に保存します。

![表示環境に合わせた操作面](docs/ja.svg)

Swift Package Manager で AppUI を追加します。`ChatTheme` で書体、余白、色を管理し、入力欄に `.chatSurface(theme)` を適用します。`EffortScale` はモデルの設定に接続します。

## 返信の表示と読み上げ

[ReplyMarkdown](docs/replies.md) で見出し、入れ子のリスト、表、段落をまたぐ選択、端末での読み上げを扱えます。ストリーミング中に区切り位置を渡すと、文の途中が見出しになるのを防げます。`ChatTheme.replyEmphasis` は標準、控えめ、見出しのみの 3 段階で、初期設定は控えめです。リンクには下線が残ります。

[ReplyTableIndex](docs/replies.md#inspect-a-table) で表に表示された文字を端末上で絞り込み、行を並べ替えられます。大きな整数や小数の精度を保ち、元の回答と行順を変更しません。

## ローカルで試す

```sh
swift test
```

iOS 17 と macOS 14 以降に対応します。26 以降の SDK でビルドすると、新しい OS で Liquid Glass が使えます。アクセシビリティ設定が優先されます。

[仕様とメンテナンス](docs/design.md) · [変更履歴](CHANGELOG.md) · [MIT ライセンス](LICENSE)
