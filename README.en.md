# app-ui-sdk

[English](README.en.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

An adaptive chat surface and portable theme values for SwiftUI applications. User themes are JSON data and stay on the device.

![The same controls on different displays](docs/en.svg)

Install the AppUI library with Swift Package Manager. Use `ChatTheme` for type, spacing and color, apply `.chatSurface(theme)` to the composer and bind `EffortScale` to your own model controls.

## Display and read a reply

Use [ReplyMarkdown](docs/replies.md) for headings, nested lists, tables, selectable text and local speech. Pass the streaming boundary so a split inside a sentence cannot create a heading. Choose standard, subtle or plain emphasis with `ChatTheme.replyEmphasis`. The default is subtle. Links retain a visible underline.

Use [ReplyTableIndex](docs/replies.md#inspect-a-table) to filter visible cells and order rows locally. Decimal values keep their precision, including large integer IDs. The original text and row order stay intact.

## Try it locally

```sh
swift test
```

Supports iOS 17 and macOS 14 onward. With the version 26 SDKs, newer systems can render native Liquid Glass. Reduced transparency and increased contrast take precedence over effects.

[Read the contract](docs/design.md) · [Change log](CHANGELOG.md) · [MIT license](LICENSE)
