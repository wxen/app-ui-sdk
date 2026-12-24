# Changes

## 0.1.0 · 2026-12-24 UTC

- Added bounded JSON themes, adaptive native material and an accessible discrete effort control. Swift 6.4.2, Xcode 27.2. Four Swift tests passed on macOS, including a sweep of 16,828 sRGB values.
- Kept existing third-party study material outside the package and source control.

## Build maintenance · 2026-12-24 UTC

The first hosted arm64 job expired in the runner queue before checkout. Switched the hosted test job to macos-26-intel for an independent architecture check. The package sources are unchanged. Continue to run the arm64 suite locally.
