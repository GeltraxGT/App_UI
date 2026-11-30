# Self_Training

30-day intense bodyweight plan app — no equipment, 6 days a week.
Built from `exercise.md` in this folder (the full spec: numbers, plan,
exercise library + image prompts, diet, water, UI analysis, storage).

## Screens

- **Today** — lime day card (Warm-up / session / Cool-down), Water card
  (+250 ml, long-press to undo), Calories card with ring, 30-day program
  bar (tap a day to catch up). "Start Day 1" card before starting,
  "Program complete" card after Day 30.
- **Plan** — "This week" carousel of session covers (Push, Legs, HIIT,
  Back, Recovery) + one carousel per muscle group (Chest, Legs, Core,
  Back, Cardio) of 150×150 exercise tiles. Tap a tile for the detail,
  tap a session to open the workout player.
- **Workout player** — warm-up (6 min, timed, every move pictured) →
  exercises (sets, rest countdown ring) → cool-down (one stretch at a
  time, 35 s each, pictured). HIIT runs as work/rest rounds. Every jump
  has a low-impact swap chip with its own picture. Each "Done set" is
  saved on the phone and never un-ticks on re-open. Timed holds get a
  5 s "Get ready" countdown; timers beep + vibrate at 3-2-1 and 0, stay
  correct if the app is backgrounded, and the screen stays awake
  (`wakelock_plus`). Rep moves have an opt-in "Follow the tempo"
  1 ⇄ 2 animation with a rep counter that auto-rests at the target
  (3 s grace, "Keep going" cancels). Per-side moves run one side at a
  time. Rest shows a "Next up" card with a +15 s button and a water
  reminder; HIIT rest shows the next move's picture big.
- **Diet** — today's meals (tap to mark eaten, veg / non-veg toggle),
  protein + calorie segmented bars, meal-ideas carousel, water schedule.
- **Progress** — weight card with ring toward the 70 kg goal, streak,
  Day 1 vs Day 29 test form, weight log, reset.

## Design

Same tokens as `Gallery_UI` + `Learning_UI` (exercise.md §6): white
background, 20 px side padding, radii 24/20/16, lime `#CDE8A0`, pink
`#FDE8F0`, blue gradient `#B9D2F5 → #7FB0E8`, primary `#2563EB`,
floating pill bottom nav (64 high, radius 32, selected `#EDEDED`).

## Storage

No server. One JSON blob in `shared_preferences` (`self_training_v1`):
start date, per-day set ticks, finished days, swaps, water, meals,
weight, Day 1 / Day 29 tests. See `lib/store.dart` (exercise.md §7).

## Images

`assets/images/exercises/` — 30 flat-vector exercise illustrations
(two panels, lime movement arrow, blue muscle highlight) + 4 warm-up
moves, 6 cool-down stretches and 5 low-impact swaps in the same style.
`assets/images/covers/` — 8 covers (Push, Legs, HIIT, Back, Recovery,
Diet, Water, avatar). `assets/images/meals/` — one flat-lay photo per
meal (7). Generated from the prompts in exercise.md §3.

## Fix round (fix.md, 2026-11-30)

A review pass on the iPhone 17 Pro simulator found 28 issues
(`fix.md` in this folder, all fixed): the set-toggle bug that
un-ticked a finished set, screen lock + silent timers, no warm-up /
cool-down pictures, wrong week-variation pictures, the diet cover
showing a man lying on the floor, the avatar showing two people, the
30-day bar numbers wrapping, unreadable session titles, mismatched
progress bar vs label, empty rest screen, cropped images
(`BoxFit.contain` on neutral now), empty pre-start screen ("This
week" carousel added), "29 days left" miscount, and golden tests
failing on macOS (skipped off Linux now).

## Run / verify

```sh
flutter pub get
flutter analyze        # 0 issues
flutter test           # 16 tests (store + widget + 2 goldens)
flutter build web
```

Goldens (`test/goldens/`, 390×844): today start, plan. They precache
asset images before capture — without that, the avatar pixel-diffed
between runs (0.57%) and the goldens were flaky.

## Notes / honest limits

- Carbs and fat show as full-day target chips on Diet, not tracked
  bars — the diet table gives no per-meal carb/fat split, so only
  protein and calories are tracked from ticked meals.
- Day counting is calendar-based from the start date (missed days stay
  missed until caught up from the 30-day bar).
- Live look on a real phone is unverified (web build renders blank in
  the sandbox; goldens are the visual check so far).
