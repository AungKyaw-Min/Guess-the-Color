# 🗃️ Data Model

## Persisted entities (SwiftData `@Model`)

### `UserProfile`
The single local user.
| Field | Type | Notes |
| --- | --- | --- |
| `id` | `UUID` | |
| `displayName` | `String` | |
| `totalXP` | `Int` | drives level via `LevelCurve` |
| `createdAt` | `Date` | |
| `lastActiveDate` | `Date?` | for streaks |
| `preferredUnit` | `String` | `"lb"` or `"kg"` |
| `earnedBadges` | `[EarnedBadge]` | relationship |

### `WorkoutSession` (strength)
| Field | Type | Notes |
| --- | --- | --- |
| `id` | `UUID` | |
| `date` | `Date` | |
| `sets` | `[SetEntry]` | relationship, cascade delete |
| `notes` | `String` | |

### `SetEntry`
| Field | Type | Notes |
| --- | --- | --- |
| `id` | `UUID` | |
| `exerciseID` | `String` | references `Exercise.id` in catalog |
| `weight` | `Double` | in the user's preferred unit |
| `reps` | `Int` | |
| `rpe` | `Double?` | rate of perceived exertion (1–10) |

### `ActivitySession` (yoga / hiking / climbing / cardio)
| Field | Type | Notes |
| --- | --- | --- |
| `id` | `UUID` | |
| `date` | `Date` | |
| `typeRaw` | `String` | maps to `ActivityType` |
| `durationMinutes` | `Double` | |
| `distanceKm` | `Double?` | hiking/climbing |
| `elevationGainM` | `Double?` | hiking/climbing |
| `detail` | `String` | style, route/grade, etc. |

### `PersonalRecord`
| Field | Type | Notes |
| --- | --- | --- |
| `id` | `UUID` | |
| `exerciseID` | `String` | |
| `bestWeight` | `Double` | |
| `bestEstimated1RM` | `Double` | |
| `achievedOn` | `Date` | |

### `EarnedBadge`
| Field | Type | Notes |
| --- | --- | --- |
| `id` | `UUID` | |
| `badgeID` | `String` | references a `Badge` |
| `earnedOn` | `Date` | |

## Static / value types

- **`MuscleGroup`** (`enum`): chest, back, shoulders, biceps, triceps, forearms, abs, quads,
  hamstrings, glutes, calves, fullBody.
- **`Muscle`** (`struct`): `id`, `name`, `group`, `region` (front/back), `nodeName`
  (SceneKit node), `summary`, `exerciseIDs`.
- **`Exercise`** (`struct`): `id`, `name`, `primaryMuscleIDs`, `activityType`, `equipment`.
- **`ActivityType`** (`enum`): strength, yoga, hiking, climbing, cardio.
- **`Achievement`** / **`Badge`** (`struct`): id, title, detail, symbol, unlock rule.
- **`LeaderboardEntry`** (`struct`): rank, name, metric value, isCurrentUser.
- **`Goal`** (`struct`): a target (e.g. reach 100 lb bench) with progress.

## Key formulas (`Core/Utilities/ProgressCalculator.swift`)

**Percent increase** — the headline metric:
```
percentChange = (new - old) / old * 100
// 10 lb → 100 lb  ⇒  (100 - 10) / 10 * 100 = 900%
```

**Estimated 1RM:**
```
Epley:   1RM = weight * (1 + reps / 30)
Brzycki: 1RM = weight * 36 / (37 - reps)
```

**Set/session volume:**
```
volume = Σ (weight × reps)
```

**Year-over-year:** compare a metric's value in a trailing 12-month window vs. the prior
12-month window, reported as an absolute delta and a percent change.

**PR detection:** a `SetEntry` is a PR for its exercise when its estimated 1RM exceeds the
current `PersonalRecord.bestEstimated1RM` (or it's the first record).

## Relationships (summary)

```
UserProfile 1──* EarnedBadge
WorkoutSession 1──* SetEntry
SetEntry *──1 Exercise (by id, via catalog)
Exercise *──* Muscle (by id, via catalog)
Muscle *──1 MuscleGroup
```
