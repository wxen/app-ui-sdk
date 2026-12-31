# app-ui-sdk

[English](README.en.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

可复用的 SwiftUI 对话界面与主题配置。用户主题是可读的 JSON 数据，保存在设备上。

![同一套控件，适配不同显示环境](docs/zh-CN.svg)

通过 Swift Package Manager 安装 AppUI。用 `ChatTheme` 管理字体、间距和色彩，为输入框添加 `.chatSurface(theme)`，再把 `EffortScale` 绑定到模型档位。

## 显示与朗读回复

用 [ReplyMarkdown](docs/replies.md) 处理标题、分层列表、表格、跨段选择和本机朗读。流式显示时传入分段位置，避免把一句话的后半截误判为标题。用 `ChatTheme.replyEmphasis` 在标准、轻柔和仅标题间切换，默认轻柔。链接保留下划线。

用 [ReplyTableIndex](docs/replies.md#inspect-a-table) 在本机筛选表格的可见文字、调整行序。大整数和小数保留原精度，回复原文和原始行序不变。

## 本地验证

```sh
swift test
```

支持 iOS 17、macOS 14 及以上版本。使用 26 版及以上 SDK 构建时，在新系统上启用原生液态玻璃。优先遵守系统辅助功能设置。

[接口与维护](docs/design.md) · [变更记录](CHANGELOG.md) · [MIT 许可证](LICENSE)
