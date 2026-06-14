# 🤝 Contributing to MuscleForge

Thanks for your interest! This guide covers how to get set up and the conventions we follow.

## Prerequisites
- macOS with **Xcode 15+** (iOS 17 SDK)
- [**XcodeGen**](https://github.com/yonsm/XcodeGen): `brew install xcodegen`

## Setup
```bash
cd MuscleForge
xcodegen generate          # regenerate the project after pulling
open MuscleForge.xcodeproj
```
The `.xcodeproj` is generated from `project.yml` and **not** committed. If you add, move, or
remove source files, just re-run `xcodegen generate`.

## Branching & commits
- Branch from `main`: `feature/<short-name>` or `fix/<short-name>`.
- Use clear, imperative commit messages ("Add streak-freeze logic").
- Keep PRs focused; describe the change and how you tested it.

## Code style
- Swift API Design Guidelines; favor value types and pure functions.
- Keep view models free of UIKit; keep `Core/Utilities` free of SwiftUI/UIKit.
- One feature per folder under `Features/` (`View` + `ViewModel` + subviews).
- Prefer dependency injection (pass services in) for testability.

## Tests
- Add unit tests for any logic in `Core/Utilities` or `Services`.
- Run tests in Xcode (⌘U) or via `xcodebuild test` before opening a PR.
- CI (`.github/workflows/ios.yml`) must stay green.

## Adding content
- **New exercises/muscles:** edit `Resources/MuscleCatalog.swift`.
- **New badges/achievements:** add to the achievement definitions and the unlock rules in
  `RewardsEngine`.

## Reporting issues
Open a GitHub issue with steps to reproduce, expected vs. actual behavior, and your Xcode /
iOS versions.
