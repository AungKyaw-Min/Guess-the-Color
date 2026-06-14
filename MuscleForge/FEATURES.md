# 🎯 Features

Detailed specification of each pillar, including the engagement mechanics designed to keep
people coming back.

## 1. 🧍 3D Body Explorer

**Goal:** make choosing what to train tactile and visual.

- A 3D body you can **rotate a full 360°** (pan) and **pinch-zoom** into.
- **Tap any muscle** to select it — the muscle highlights and a detail sheet appears with:
  - the muscle group it belongs to,
  - a short description / function,
  - **recommended exercises** that target it (from the catalog),
  - your **recent volume & last PR** for those exercises.
- Front/back toggle (Phase 1 with a real model).
- "Train this" jumps straight into logging an exercise for that muscle.

**MVP note:** the body is a procedural placeholder; node names map to muscle IDs so the
interaction is real today and a rigged model drops in later unchanged.

## 2. 🤔 "Not sure what to train?"

**Goal:** remove decision paralysis for beginners and busy users.

A short wizard collects:
- **Goal** — build muscle / get stronger / general fitness / mobility & recovery,
- **Experience** — beginner / intermediate / advanced,
- **Available equipment** — full gym / dumbbells / bodyweight / bands,
- **Time & recovery** — minutes available, days since last session.

The `RecommendationEngine` then:
1. Analyzes your **recent training volume per muscle group** to find what's **under-trained**.
2. Generates a **balanced session** biased toward neglected groups and your goal.
3. Explains *why* each exercise was picked ("your back is undertrained this week").

It also produces a **weekly split suggestion** for users who want a repeatable plan.

## 3. 🧘 All-in-one activity tracking

One app, four first-class activity types — each with the metrics that matter:

| Activity | Tracked metrics |
| --- | --- |
| **Strength** | exercise, sets × reps × weight, estimated 1RM, RPE |
| **Yoga** | duration, style, poses/flows, perceived effort |
| **Hiking** | distance, elevation gain, duration, pace |
| **Mountain climbing** | route/grade, elevation, duration, ascents |

All activities feed the same XP, streak, and leaderboard systems, so cross-training counts.

## 4. 📈 Long-term progress

**Goal:** make a *decade* of improvement visible and motivating.

- **Per-exercise strength curves** over time (Swift Charts).
- **Estimated 1RM** trend (Epley/Brzycki) even when you don't test a true max.
- **Personal records** with automatic detection and celebration.
- **Percent increase**, the headline metric:
  > Bench press: **10 lb → 100 lb** this year = **+900%**
- **Year-over-year** comparisons and lifetime totals (volume lifted, sessions, distance,
  elevation climbed).
- **Per-muscle-group** development overview so you can see balance at a glance.

See [`DATA_MODEL.md`](DATA_MODEL.md) for the exact formulas.

## 5. 🏆 Leaderboards

**Goal:** friendly competition and social proof.

- Ranked boards by **total volume**, **current streak**, and **improvement %**.
- Scopes: **global** and **friends** (friends arrive with the Phase 2 backend).
- Your own rank is always pinned so you can see how far to the next position.
- MVP uses a local mock service seeded with believable competitors.

## 6. 🎁 Rewards & gamification (the retention engine)

**Goal:** make showing up feel rewarding every single day.

- **XP** for every logged set/activity; **levels** via a smooth XP curve.
- **Streaks** — consecutive active days, with streak-freeze grace and reminders.
- **Daily challenges** — small, rotating goals ("log a back exercise", "20-min yoga").
- **Badges & achievements** — milestone unlocks (first PR, 100 sessions, +50% on a lift,
  1,000 m climbed, 30-day streak…).
- **Milestone celebrations** — confetti moments on PRs, level-ups and streak milestones.
- **Weekly recap** — a shareable summary of what you accomplished.

### Why people keep coming back
The loop is deliberate: **clear daily goal → quick logging → immediate reward (XP, streak,
maybe a badge) → visible long-term progress → social comparison.** Each session advances
multiple progress bars at once (level, streak, challenge, leaderboard rank, PR proximity),
so there's always a reason to return tomorrow.
