# 🏛️ Architecture

## Overview

MuscleForge is a **local-first SwiftUI app** using the **MVVM** pattern. The UI observes
view models; view models talk to **services**; services own persistence and domain logic.
Pure, testable calculators live in `Core/Utilities`.

```
        ┌──────────────┐      observes      ┌────────────────┐
        │  SwiftUI View │ ◀───────────────── │   ViewModel    │
        └──────────────┘                     └───────┬────────┘
                                                     │ calls
                              ┌──────────────────────┼───────────────────────┐
                              ▼                       ▼                        ▼
                    ┌──────────────────┐   ┌────────────────────┐   ┌──────────────────┐
                    │ PersistenceCtrl  │   │ RecommendationEngine│   │   RewardsEngine  │
                    │   (SwiftData)    │   │ LeaderboardService  │   │ ProgressCalculator│
                    └──────────────────┘   └────────────────────┘   └──────────────────┘
```

## Layers

### App (`App/`)
`MuscleForgeApp` is the `@main` entry. It builds the SwiftData `ModelContainer`, runs the
first-launch seeder (`SampleData`), and shows `RootTabView` (Dashboard, Body, Train,
Progress, Profile).

### Models (`Models/`)
A mix of:
- **SwiftData `@Model` classes** for persisted state: `WorkoutSession`, `SetEntry`,
  `ActivitySession`, `UserProfile`, `PersonalRecord`, `EarnedBadge`.
- **Value types** (`struct`/`enum`) for static or computed data: `Muscle`, `MuscleGroup`,
  `Exercise`, `ActivityType`, `Achievement`, `Badge`, `LeaderboardEntry`, `Goal`.

The muscle/exercise *catalog* is static (`Resources/MuscleCatalog.swift`); user *history*
is persisted via SwiftData.

### Core utilities (`Core/Utilities/`)
Pure functions, no UIKit/SwiftUI imports, fully unit-testable:
- **`ProgressCalculator`** — percent change, estimated 1RM (Epley & Brzycki), total volume,
  PR detection, year-over-year deltas.
- **`StreakTracker`** — current/longest streak from a set of active dates.
- **`LevelCurve`** — XP↔level mapping and progress-to-next-level.

### Services (`Services/`)
- **`PersistenceController`** — wraps the SwiftData `ModelContainer`; provides a shared
  instance and an in-memory variant for previews/tests.
- **`RecommendationEngine`** — turns a questionnaire + recent training volume into a
  recommended session, surfacing under-trained muscle groups.
- **`LeaderboardService`** — `protocol` + a local mock implementation (`LocalLeaderboardService`)
  seeded from sample data. A networked implementation drops in later.
- **`RewardsEngine`** — awards XP, recomputes level/streak, and evaluates badge/achievement
  unlock rules after each logged session.
- **`NotificationService`** — thin wrapper over `UNUserNotificationCenter` for streak and
  challenge reminders.

### Features (`Features/<Feature>/`)
Each feature folder is self-contained (`View` + `ViewModel` + any subviews):
`Dashboard`, `BodyExplorer`, `Recommendations`, `Activities`, `Progress`, `Leaderboard`,
`Rewards`, `Profile`.

## 3D Body Explorer

`BodyExplorerView` hosts a `BodySceneView` (`UIViewRepresentable` around `SCNView`).
`BodyModelLoader` returns an `SCNScene`:
- **MVP:** builds a stylized body procedurally from SceneKit primitives, naming each node
  with a `Muscle.id` so hit-testing maps a tap back to a muscle.
- **Future:** loads a bundled `.scn`/`.usdz` rigged anatomy model with the same node-naming
  convention — no view changes required.

Gestures: pan = orbit (full 360°), pinch = zoom (clamped), tap = `hitTest` → select muscle →
highlight node + present `MuscleDetailView`.

## Data flow when you log a workout

1. `ActivityLogView` collects sets/metrics and calls `PersistenceController` to insert a
   `WorkoutSession` / `ActivitySession`.
2. `RewardsEngine.process(session:)` awards XP, updates streak/level, evaluates badges.
3. `ProgressCalculator` recomputes PRs and percent changes for affected exercises.
4. Dashboard, Progress, Leaderboard and Rewards views react to the updated store.

## Build system

The Xcode project is **not committed**; it is generated from [`project.yml`](project.yml)
with [XcodeGen](https://github.com/yonsm/XcodeGen). This keeps diffs clean and avoids
`project.pbxproj` merge conflicts. CI (`.github/workflows/ios.yml`) installs XcodeGen,
generates the project, and runs `xcodebuild` on a macOS runner to verify it compiles.

## Testing strategy

- **Unit tests** target the pure utilities and engines (`ProgressCalculator`,
  `RecommendationEngine`, `RewardsEngine`, `StreakTracker`, `LevelCurve`).
- **Previews** use the in-memory persistence variant with seeded sample data.
- **CI** guarantees the whole project builds for the iOS simulator on every push.
