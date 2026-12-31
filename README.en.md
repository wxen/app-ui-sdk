# app-ui-sdk

[English](README.en.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

An adaptive chat surface and portable theme values for SwiftUI applications. User themes are JSON data and stay on the device.

![The same controls on different displays](docs/en.svg)

Install the AppUI library with Swift Package Manager. Use `ChatTheme` for type, spacing and color, apply `.chatSurface(theme)` to the composer and bind `EffortScale` to your own model controls.

## Display and read a reply

Use [ReplyMarkdown](docs/replies.md) for headings, lists, tables and local read-aloud text. Pass a fragment boundary from the streaming buffer so a split in the middle of a sentence cannot create a heading. `ReplyTypography` uses semibold emphasis and underlines links even with a monochrome accent.

## Try it locally

```sh
swift test
```

Supports iOS 17 and macOS 14 onward. With the version 26 SDKs, newer systems can render native Liquid Glass. Reduced transparency and increased contrast take precedence over effects.

[Read the contract](docs/design.md) · [Change log](CHANGELOG.md) · [MIT license](LICENSE)
