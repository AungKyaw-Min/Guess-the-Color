# 🏋️ MuscleForge

> Train smarter. See every muscle. Watch a decade of progress.

**MuscleForge** is an all-in-one iOS fitness companion built around an interactive **3D
anatomical body**. Tap a muscle to learn how to train it, let the app tell you what to
train when you're not sure, log everything from heavy lifts to yoga, hikes and mountain
climbs — and watch precise, long-term progress (e.g. *bench press 10 lb → 100 lb this
year = **+900%***). Leaderboards, streaks, levels and badges keep you coming back.

> **Status:** `v0.1.0` — working MVP scaffold (SwiftUI + SwiftData + SceneKit). The 3D body
> currently uses a **procedural placeholder model**; see
> [`docs/3D_MODEL_GUIDE.md`](docs/3D_MODEL_GUIDE.md) to drop in a real rigged anatomy asset.

---

## ✨ Core features

| Pillar | What it does |
| --- | --- |
| 🧍 **3D Body Explorer** | Rotate 360°, pinch-zoom, and tap any muscle to select it and see recommended exercises. |
| 🤔 **"Not sure what to train?"** | A short wizard (goal, experience, equipment, recovery) + analysis of your *under-trained* muscles generates a balanced session for you. |
| 🧘 **All-in-one activities** | One app for **strength**, **yoga**, **hiking** and **mountain climbing** — each with the right metrics. |
| 📈 **Long-term progress** | Per-muscle & per-exercise strength curves, estimated 1RM, personal records, % increase and year-over-year deltas. |
| 🏆 **Leaderboards** | Compete by total volume, streak length, or improvement %. |
| 🎁 **Rewards & gamification** | XP, levels, streaks, daily challenges, badges and achievements — the retention engine. |

## 🧱 Tech stack

- **iOS 17+**, **Swift 5.9**, **SwiftUI** (MVVM)
- **SwiftData** — local-first persistence
- **SceneKit** — interactive 3D body
- **Swift Charts** — progress visualization
- **XcodeGen** — generates the `.xcodeproj` from [`project.yml`](project.yml)

## 🚀 Getting started

You need a Mac with **Xcode 15+**.

```bash
# 1. Install the project generator (one time)
brew install xcodegen

# 2. Generate the Xcode project
cd MuscleForge
xcodegen generate

# 3. Open and run
open MuscleForge.xcodeproj
# Select the "MuscleForge" scheme + an iOS 17 simulator, then ⌘R
```

On first launch the app **seeds a full muscle/exercise catalog and a year of demo history**,
so every screen (charts, leaderboard, rewards) is populated and explorable immediately.

## 📁 Project layout

```
MuscleForge/
├── project.yml                 # XcodeGen project definition
├── docs/3D_MODEL_GUIDE.md      # how to add a real 3D anatomy asset
├── .github/workflows/ios.yml   # macOS CI: xcodegen generate + xcodebuild
└── MuscleForge/                # app source
    ├── App/                    # entry point + root tab bar
    ├── Models/                 # SwiftData models + value types
    ├── Core/Utilities/         # ProgressCalculator, StreakTracker, LevelCurve
    ├── Services/               # persistence, recommendations, rewards, leaderboard
    ├── Resources/              # muscle catalog + sample data seeder
    └── Features/               # Dashboard, BodyExplorer, Recommendations,
                                # Activities, Progress, Leaderboard, Rewards, Profile
```

See [`ARCHITECTURE.md`](ARCHITECTURE.md) for the full module map and
[`FEATURES.md`](FEATURES.md) for detailed feature specs.

## 🗺️ Roadmap

The MVP is local-first and single-device. Real rigged 3D assets, a cloud backend with
social leaderboards, Apple HealthKit / Apple Watch, and an AI coach are planned — see
[`ROADMAP.md`](ROADMAP.md).

## 🤝 Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## 📄 License

[MIT](LICENSE) © Aung Kyaw Min
