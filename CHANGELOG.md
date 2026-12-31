# Changes

## Unreleased · 2026-12-31 UTC

- Add a [local table index](docs/replies.md#inspect-a-table) with substring filters, stable ordering and exact decimal comparisons. Return original row indices and retain the visible labels.
- Identify explicit single-level quotations while keeping comparison operators in ordinary text.
- Added reusable, bounded Apple reply markup, heading and list boundaries, explicit emphasis, numeric operator preservation and table accessibility text.
- Added a separate local read-aloud projection that retains visible link labels, code and list order. It has no speech, account or networking dependency.
- Keep empty code blocks and empty link labels silent. A visible bare URL still reads as text.
- Added a continuous plain-text projection for native selection across paragraphs and tables. Local speech keeps its separate list and spacing rules.
- Added three display weights for inline emphasis and bounded list depth. New and older themes without an explicit choice use subtle emphasis. Heading styles stay under host control.
- Verified with Swift 6.4.2 and Xcode 27.2 on Apple silicon. All 27 Swift package tests passed. The package type-checked for iOS 17, 18 and 27.2.

## 0.1.0 · 2026-12-24 UTC

- Added bounded JSON themes, adaptive native material and an accessible discrete effort control. Swift 6.4.2, Xcode 27.2. Four Swift tests passed on macOS, including a sweep of 16,828 sRGB values.
- Kept existing third-party study material outside the package and source control.

## Build maintenance · 2026-12-24 UTC

The first hosted arm64 job expired in the runner queue before checkout. Switched the hosted test job to macos-26-intel for an independent architecture check. The package sources are unchanged. Continue to run the arm64 suite locally.
