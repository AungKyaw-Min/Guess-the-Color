# Changelog

All notable changes to MuscleForge are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] — 2026-06-14
### Added
- Initial working MVP scaffold.
- SwiftUI app shell with tab navigation (Dashboard, Body, Train, Progress, Profile).
- SwiftData persistence and first-launch sample-data seeding (catalog + 1 year of history).
- **3D Body Explorer** with a procedural placeholder model: 360° rotate, pinch-zoom,
  tap-to-select muscle, and a muscle detail sheet with recommended exercises.
- **"Not sure what to train?"** recommendation wizard backed by `RecommendationEngine`
  (under-trained muscle analysis).
- **Unified activity logging** for strength, yoga, hiking, and mountain climbing.
- **Progress dashboard**: strength curves, estimated 1RM, percent increase, PRs, and
  year-over-year comparisons via `ProgressCalculator`.
- **Local leaderboard** (mock `LeaderboardService`) by volume / streak / improvement.
- **Rewards engine**: XP, levels, streaks, daily challenges, badges, and achievements.
- Documentation: README, ROADMAP, ARCHITECTURE, FEATURES, DATA_MODEL, CONTRIBUTING, and a
  3D model integration guide.
- `project.yml` (XcodeGen) and a macOS GitHub Actions build workflow.

[0.1.0]: https://github.com/AungKyaw-Min/muscle-forge/releases/tag/v0.1.0
