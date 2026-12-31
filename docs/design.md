# Integration and maintenance

Use `https://github.com/wxen/app-ui-sdk.git` or its [Gitee mirror](https://gitee.com/wxever/app-ui-sdk) as a source dependency, or vendor the Swift files under Sources/AppUI along with the license. Record the upstream commit. A library can also be used by path in Package.swift with `.package(path: "../app-ui-sdk")`.

```swift
import AppUI
import SwiftUI

struct ComposerBar: View {
    @Binding var effort: Int
    var theme: ChatTheme
    var body: some View {
        EffortScale(selection: $effort, title: "Effort",
                    values: ["Auto", "Low", "Medium", "High", "Max"],
                    accent: theme.accent.color)
            .padding(20)
            .chatSurface(theme)
            .preferredColorScheme(theme.colorScheme)
    }
}
```

Encode a theme with JSONEncoder. Decode it with JSONDecoder. Use the sample [theme.json](theme.json) to share values. Missing properties use the default theme. Unknown fields have no effect and invalid enums or malformed colors fail decoding. Color strings contain six hexadecimal sRGB digits. Limits are 13–26 points for the base text size, 0–14 points for additional line spacing, 4–32 points for corners and 500–1160 points for preferred reading width. Hosts should apply Dynamic Type scaling after choosing the base size and cap the layout at available width. Use `Ink.foreground` against solid swatches. Check the final result again over wallpaper or translucent material.

Put glass on navigation and input controls, keep the reading area clear, and make actions usable with transparency and motion disabled. Do not stack multiple blur effects. Keyboard and assistive input should reach the same actions as touch. The application owns the selected model, the meaning of effort levels and any platform icon changes.

## Reply rendering

The [reply guide](replies.md) covers the display boundary between generated text and the next preview fragment. Keep original messages in the client. Only pass a derived reading to a local speech engine.

## Engineering notes

The design follows [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass) and [Applying Liquid Glass to custom views](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views). [Apple design resources](https://developer.apple.com/design/resources/), [Kelivo](https://github.com/Chevey339/kelivo), [Operit](https://github.com/AAswordman/Operit) and [GetStream’s reference list](https://github.com/GetStream/awesome-liquid-glass) are research references. This package contains original implementation only. Do not publish local study archives.

Check SwiftUI availability in the target SDK before changing the native branch. Test at minimum and current OS deployment targets, in light and dark mode, at narrow, split and desktop widths. Inspect larger type, keyboard focus, VoiceOver, reduced motion and high contrast. Add a regression fixture before changing bounds or encodings. Run `swift test`, record the SDK, date and behavior change in the log and verify both remotes. Additive keys should decode on older clients. A breaking schema needs a migration and a major version. Pin the previous revision in consuming apps until smoke tests pass.
