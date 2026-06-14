# 🗺️ MuscleForge Roadmap

This roadmap is intentionally phased so each milestone ships something usable.

## ✅ Phase 0 — MVP scaffold (`v0.1.0`, current)
Local-first, single-device, fully explorable with seeded demo data.

- [x] SwiftUI app shell with tab navigation
- [x] SwiftData models + persistence
- [x] Muscle/exercise catalog + one year of seeded demo history
- [x] 3D Body Explorer (procedural placeholder model) with rotate / zoom / tap-to-select
- [x] "Not sure what to train?" recommendation wizard
- [x] Unified activity logging: strength, yoga, hiking, climbing
- [x] Progress dashboard: strength curves, % increase, PRs, year-over-year
- [x] Local leaderboard (mock service)
- [x] Rewards engine: XP, levels, streaks, badges, achievements, daily challenges
- [x] macOS CI that builds the project

## 🔜 Phase 1 — Real content & polish (`v0.2.0`)
- [ ] Replace the procedural body with a **real rigged 3D anatomy model** (see
      [`docs/3D_MODEL_GUIDE.md`](docs/3D_MODEL_GUIDE.md)); front/back + per-muscle highlight
- [ ] Expand the exercise library (form cues, video links, equipment variants)
- [ ] Onboarding flow + unit preferences (lb/kg, metric/imperial)
- [ ] Rest timer, supersets, RPE/tempo logging
- [ ] Unit tests for `ProgressCalculator`, `RecommendationEngine`, `RewardsEngine`

## 🌩️ Phase 2 — Cloud & social (`v0.3.0`)
- [ ] Backend API (accounts, sync, real leaderboards)
- [ ] Friends, following, clubs/teams
- [ ] Global + friends leaderboards by volume / streak / improvement %
- [ ] Shareable progress cards & weekly recaps
- [ ] Push notifications (streak reminders, challenge drops, friend activity)

## ⌚ Phase 3 — Ecosystem (`v0.4.0`)
- [ ] **Apple HealthKit** integration (import workouts, write activity)
- [ ] **Apple Watch** companion (live logging, heart rate, GPS for hikes/climbs)
- [ ] Live GPS + elevation tracking for hiking & mountain climbing
- [ ] Widgets & Live Activities (streak, today's plan, active session)

## 🤖 Phase 4 — Intelligence (`v1.0.0`)
- [ ] AI coach: adaptive programs that respond to your logged progress & recovery
- [ ] Plateau detection + auto-deload suggestions
- [ ] Form analysis (camera/pose) for key lifts and yoga poses
- [ ] Injury-aware substitutions

## 💡 Backlog / ideas
- iPad layout, Mac Catalyst
- Marketplace for programs created by coaches
- Seasonal challenges & limited-time badges
- Body-measurement & progress-photo tracking with privacy controls
