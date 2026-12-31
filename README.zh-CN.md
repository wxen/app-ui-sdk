# app-ui-sdk

[English](README.en.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

可复用的 SwiftUI 对话界面与主题配置。用户主题是可读的 JSON 数据，保存在设备上。

![同一套控件，适配不同显示环境](docs/zh-CN.svg)

通过 Swift Package Manager 安装 AppUI。用 `ChatTheme` 管理字体、间距和色彩，为输入框添加 `.chatSurface(theme)`，再把 `EffortScale` 绑定到模型档位。

## 显示与朗读回复

用 [ReplyMarkdown](docs/replies.md) 处理标题、列表、表格和本机朗读文字。流式显示时传入分段位置，避免把一句话的后半截误判为标题。`ReplyTypography` 使用半粗体强调重点，单色主题下也用下划线标出链接。

## 本地验证

```sh
swift test
```

支持 iOS 17、macOS 14 及以上版本。使用 26 版及以上 SDK 构建时，在新系统上启用原生液态玻璃。优先遵守系统辅助功能设置。

[接口与维护](docs/design.md) · [变更记录](CHANGELOG.md) · [MIT 许可证](LICENSE)
