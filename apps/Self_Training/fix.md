# Self_Training — Layout & Content Fix List

Checked on **2026-11-30**: pulled `main` at `1950ece` ("Add Self_Training 30-day bodyweight plan app"), ran it on the **iPhone 17 Pro simulator** (402×874 pt), and opened every tab plus the workout player.

- `flutter analyze`: **no issues**
- `flutter test`: **12 pass, 2 fail** (golden image tests, see #13)
- Screenshots: `app_screenshorts/2026-11-30/self_training/01_today_start.png` … `09_rest.png`

Priority: **P1** = clearly broken or looks wrong, **P2** = off or inconsistent, **P3** = polish.

---

## Summary

| # | P | Screen | Problem | File |
|---|---|---|---|---|
| 1 | P1 | Today | Day numbers in the 30-day bar wrap into 2 lines ("1 / 1", "2 / 0") | `lib/screens/today.dart:524-564` |
| 2 | P1 | Today | Avatar shows two people (full body + face) squeezed into one circle | `lib/screens/today.dart:79-82`, `assets/images/covers/avatar.png` |
| 3 | P1 | Diet | Meal ideas cover is a man **lying on the floor** next to a plate, and the same image is used for every meal | `lib/screens/diet.dart:478-481`, `assets/images/covers/cover_diet.png` |
| 4 | P1 | Workout | Week 1 says "8 **incline**" but shows the full push-up image | `lib/screens/workout.dart:~557` |
| 5 | P2 | Plan | White session titles are hard to read on the light cover images and run over the figure | `lib/screens/plan.dart:150-180` |
| 6 | P2 | Today | Date wraps to "Mon · Nov" / "30" | `lib/screens/today.dart:266-285` |
| 7 | P2 | Today, Progress | Two cards side by side have different heights | `today.dart:370-382`, `progress.dart` two-up row |
| 8 | P2 | Workout | Top bar shows 9 segments but the label says "Exercise 1 of 7"; 2 segments are filled on the first exercise | `lib/screens/workout.dart` header |
| 9 | P2 | Workout | Rest screen: bottom half is empty | `lib/screens/workout.dart` rest view |
| 10 | P2 | All images | Exercise images don't match in style: different people, panel numbers in different sizes and places, some 2-panel, some 5-panel | `assets/images/exercises/*.png` |
| 11 | P2 | Workout, Plan | Images cropped by `BoxFit.cover`: feet cut off (push-up), Pike push-up tile shows half a body | `workout.dart`, `plan.dart` tiles |
| 12 | P3 | Today (before start) | Bottom 40% of the screen is empty | `lib/screens/today.dart` start state |
| 13 | P3 | Tests | Golden tests fail on macOS (4.3% and 2.6% pixel difference) | `test/goldens/*.png` |
| 14 | P3 | Progress | Weight card's scale icon does nothing; the weight entry is far down the page | `lib/screens/progress.dart` |
| 15 | P3 | Today | "29 days left" on Day 1 with 0 days done reads like a miscount | `lib/screens/today.dart:491` |

---

## Details and fixes

### 1. P1 — 30-day bar numbers wrap (Today)
**Seen:** each of the 30 segments is about 9 px wide, so "10"–"30" break into two stacked digits (`07_today_day1.png`).
**Fix:** take the numbers out of the bar and show only the current day number above it. Make the bar a plain row of coloured segments like Learning_UI.

```dart
// today.dart, inside the segment Container: delete the Center(Text('$d')) child.
child: null,
```
Then add one line under the bar:
```dart
Text('Day $day', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
```
Tapping a segment still opens that day. If you want numbers, use **two rows of 15** (`Wrap` or two `Row`s) with `fontSize: 10`. That gives about 20 px per segment, enough for 2 digits.

### 2. P1 — Avatar shows two people (Today)
**Seen:** `avatar.png` is a 2048×1152 sheet with a full-body figure **and** a round face. `CircleAvatar` squeezes both in.
**Fix (fast):** crop the right half to a square:
```bash
cd apps/Self_Training/assets/images/covers
sips -c 1152 1152 --cropOffset 0 896 avatar.png --out avatar.png
```
(check the result; adjust the offset until only the round face is in it).
**Fix (image prompt):** regenerate as 1:1:
`STYLE … Head-and-shoulders portrait of the athlete, centred, smiling, plain #F7F7F7 background, square 1:1, 512x512, single figure only.`

### 3. P1 — Diet cover is wrong (Diet)
**Seen:** `cover_diet.png` shows the athlete lying flat next to a thali. Every card in "Meal ideas" uses this same image, and the plate sits under the white text.
**Fix:**
1. Regenerate with **no person**:
   `Top-down flat lay of one balanced Indian meal on a white plate: dal, paneer or chicken curry, 2 roti, rice, cucumber-tomato salad, small bowl of curd, on a light wooden table, no people, no hands, flat vector, 16:9, 1600x900.`
2. Better: one image per meal (`meal_breakfast.png`, `meal_lunch.png`, `meal_dinner.png`, `meal_snack.png`) and add an `image` field to the `Meal` class in `data.dart`. Then in `diet.dart:479` use `meal.image` instead of the fixed path.
3. Add `alignment: Alignment(0, -0.2)` so the plate sits above the text gradient.

### 4. P1 — Wrong image for the week's variation (Workout)
**Seen:** Day 1 push-up shows "Set 1 of 3 · 8 incline" with the full push-up picture.
**Fix:** when the week's rep text contains a variation, show that variation's image. Add an optional `variantId` per week in the session data (`data.dart`), for example `pushup` week 1 → `incline_pushup`, week 3–4 squat → `squat` (pause), glute bridge week 3–4 → `single_leg_bridge`. In `workout.dart` use `exercises[variantId ?? ex.id].image`.

### 5. P2 — Session cover text hard to read (Plan)
**Seen:** "Session A · Push + Core" in 24 px white over a light cream image; it wraps to 2 lines and covers the athlete's head (`02_plan.png`).
**Fix:**
```dart
// plan.dart session card gradient
colors: [Colors.transparent, Color(0xB3000000)], // 70% instead of 40%
stops: [0.35, 1.0],
```
- Shorten the title to `session.name` ("Push + Core") and move "Session A" into the small subtitle line.
- `fontSize: 22`, `maxLines: 1`, `overflow: TextOverflow.ellipsis`.
- `alignment: Alignment(0, -0.6)` on the `Image.asset` so the figure sits in the top half.

### 6. P2 — Date wraps (Today)
**Seen:** "Mon · Nov / 30" because the left column is fixed at `width: 84`.
**Fix:** `width: 96` and `maxLines: 1, softWrap: false` on the date `Text`, or split it into two lines on purpose: weekday on one line ("Monday"), date on the next ("Nov 30").

### 7. P2 — Side-by-side cards not the same height (Today, Progress)
**Seen:** the Water card is taller than the Calories card; on Progress the Weight card is taller than the Streak card.
**Fix:** make the row stretch:
```dart
IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [Expanded(child: water), SizedBox(width: T.cardGap), Expanded(child: calories)],
  ),
)
```
Then use a `Spacer()` above the ring in the shorter card so the ring sits at the bottom.

### 8. P2 — Progress bar doesn't match the label (Workout)
**Seen:** 9 segments (warm-up + 7 + cool-down) and the label "Exercise 1 of 7"; opening Session A from Today marks warm-up done.
**Fix:** use the same count for both. Either show `Step ${step + 1} of ${steps.length}` with 9 segments, or show 7 segments and keep "Exercise 1 of 7". Only mark warm-up as done if it was actually ticked.

### 9. P2 — Empty rest screen (Workout)
**Seen:** timer and Skip button, then nothing below (`09_rest.png`).
**Fix:** under "Skip rest" add a "Next up" card: 120×120 image of the next exercise, its name, sets × reps, and a **+15 s** button. Also put a sip-of-water reminder there to tie in the water plan.

### 10. P2 — Exercise images don't match each other
**Seen:** different faces and builds, panel numbers big/small/circled/missing, and Prone Y-T-W uses 5 boxed panels while others use 2 open panels (`03_plan_scrolled.png`).
**Fix:** regenerate the odd ones with the **same STYLE line** from `exercise.md` section 3, and add these to it:
```
same character in every image: short dark curly hair, light stubble, medium-brown skin,
charcoal T-shirt, black shorts, barefoot; panel numbers "1" and "2" in 48 px dark grey
in the top-left corner of each panel; exactly two panels unless stated; 1600x1600.
```
Redo first: `ytw_raise`, `table_row`, `pike_pushup`, `high_knees`, `mountain_climber`, `superman`.

### 11. P2 — Images cropped
**Seen:** feet cut off in the push-up image on the workout screen; Pike push-up tile shows half a body.
**Fix:** exercise images are already square with white space, so use `BoxFit.contain` on a `T.neutral` background instead of `BoxFit.cover` for **exercise** images. Keep `cover` only for the 16:9 **cover** images.

### 12. P3 — Empty space before start (Today)
**Fix:** under the start card, show "This week" (the 7 session cover cards from Plan, the same carousel) so the first screen is not half empty and shows what's coming.

### 13. P3 — Golden tests fail on macOS
**Seen:** `goldens/today_start_390x844.png` 4.30% and `goldens/plan_390x844.png` 2.60% pixel difference. The goldens were most likely made on another OS where fonts render differently.
**Fix:** regenerate on this Mac and commit:
```bash
flutter test --update-goldens test/widget_test.dart
```
Or tag golden tests and skip them off the machine that made them.

### 14. P3 — Weight card does nothing (Progress)
**Fix:** make the scale icon / whole card open a small bottom sheet with the weight `TextField` that's already lower on the page (`progress.dart:399`), and show progress toward 70 kg in the ring (`(90 - current) / 20`).

### 15. P3 — "29 days left" on Day 1
**Fix:** count today as left until it's finished: `daysLeft = 30 - store.finishedCount`, or label it "Day 1 of 30".

---

---

## Follow-along check: can you do the workout while watching the phone?

**Short answer: partly.** You can follow the strength days set by set (picture, cue, sets × reps, rest timer), and HIIT runs on its own (work → rest → next move). But it is **not** a hands-free, watch-and-copy player yet: there is **no animation, no sound and no vibration**, the **screen goes to sleep**, warm-up and cool-down have **no pictures**, and one bug **undoes a finished set**.

Checked in `lib/screens/workout.dart` and on the simulator (`10_reopen_unticked.png`).

| # | P | Problem | What happens to you | Fix |
|---|---|---|---|---|
| 16 | **P1** | Re-opening a workout **un-ticks** a done set | Did set 1, left the screen, came back: it says "Set 1 of 3" again with set 1 shown done. Tap "Done set" and set 1 becomes **not done**; label jumps to "Set 2 of 3" with 0 dots. Confirmed on simulator. | `Store.tickSet` **toggles** (`!sets[i]`). Add `Store.setDone(day, ex, i, total, true)` that **sets** true, use it in `_onDoneSet` and `_onWorkComplete`. In `initState`, start `_set` at the first not-done set and `_step` at the first not-done exercise. |
| 17 | **P1** | No sound or vibration when a timer ends | You're on the floor in a plank; rest/hold ends silently, you have to keep looking at the phone. | At 3-2-1 and at 0: `HapticFeedback.heavyImpact()` + `SystemSound.play(SystemSoundType.alert)` (both built into Flutter, no package). Better: short beep files with `audioplayers`, and optional voice ("Rest. Next: pike push-up") with `flutter_tts`. |
| 18 | **P1** | Screen locks mid-workout | iPhone auto-locks after 30 s–1 min; the `Timer` stops while locked, so rest/HIIT timers **pause** and the flow stalls. | Add `wakelock_plus`: `WakelockPlus.enable()` in the player's `initState`, `disable()` in `dispose`. Also store the timer's end time (`DateTime`) instead of counting ticks, so it stays right if the app is backgrounded. |
| 19 | **P1** | No movement animation | Each move is two still pictures ("1" start, "2" end). You see the positions, not the movement or speed. | Cheapest real fix: the image is already two panels, so crop each half and **cross-fade 1 ⇄ 2** every rep tempo (e.g. 1.5 s down, 1.5 s up) with `AnimatedSwitcher`/`AnimatedCrossFade`. Show a "DOWN… UP…" tempo label in time with it. Full fix: 3–4 frame loops or short Lottie/MP4 clips per exercise (prompts in `exercise.md` §3 already ask for 3-frame GIFs for HIIT moves). |
| 20 | **P1** | Warm-up has no pictures or how-to | Warm-up timer shows only "Inchworm walk-outs" + ring. A beginner doesn't know what a good-morning or inchworm looks like. | Give warm-up moves exercise ids (`inchworm` image already exists; add `good_morning`, `arm_circles`, `hip_circles`, `step_jack` images) and show the same image + cue layout as exercises. |
| 21 | P2 | Cool-down has no timer and no pictures | Just a list of 6 stretch names, then "Finish Day". No 30–40 s holds are timed. | Run cool-down like warm-up: one stretch at a time, image, 35 s ring, auto-next. Add stretch images (chest opener, quad, hamstring fold, child's pose, cobra, figure-4). |
| 22 | P2 | Rep sets need a tap every set, with no rep counter | You do 8 push-ups, stand up, tap "Done set". Fine, but there's nothing to count reps for you. | Optional tempo counter: the 1 ⇄ 2 animation (#19) counts "1… 2… 3…" up to the target reps, then auto-starts rest. Keep "Done set" for people who go at their own pace. |
| 23 | P2 | Text too small to read from the floor | Cue 14 px, "Set 1 of 3 · 8 incline" 15 px grey. From a mat 1.5–2 m away you can't read it. | Workout screen: reps target **48 px bold** ("8 reps"), set label 18 px, timer ring 220 px with 56 px digits. Cue text collapsible under the image. |
| 24 | P2 | Per-side moves don't tell you to switch | "8/side" lunges, dead bugs, side planks: one timer/tap for both sides. | For `/side` targets: show "Left side" then "Right side" (same set), with a beep at the switch. For timed side planks, run two holds. |
| 25 | P2 | HIIT rest shows only the next move's name | 15–20 s rest in weeks 3–4 is too short to read a name and remember the move. | During HIIT rest show the next move's image (large) + name, and say it out loud (#17). |
| 26 | P2 | No "get ready" countdown | Timed holds and HIIT start instantly when tapped; you're still standing with the phone in your hand. | 5-second "Get ready" ring (with beeps) before every timed hold, the first HIIT move, and after each round break. |
| 27 | P3 | No pause button | Doorbell rings mid-HIIT: only option is X (loses the timer) or "Done early". | Add Pause/Resume next to the ring (`_phase` already exists; add `_paused`). |
| 28 | P3 | Picture doesn't change when you tap the low-impact chip for some moves | Push-up → incline works (has its own image), but swaps whose `lowImpactId` is null keep the same image. | Give every swap an `lowImpactId` with its own image (step jack, step-back burpee, plank step-out, skater step, march). |

### What already works for following along
- Order is right: warm-up → exercises in plan order → cool-down → "Finish Day".
- Sets, reps and rest come from the correct week (Day 1 = Week 1, 60 s rest).
- Rest ring counts down and moves to the next set on its own.
- Timed holds (plank, wall sit, hollow hold) have a "Start 20 s timer" button and tick the set when done.
- HIIT runs hands-free: work → rest → next move → 90 s round break → next round → cool-down.
- Low-impact chip is on every jumping move.
- "Next: …" line shows the coming exercise.

### Order to fix for follow-along
16 (data bug) → 18 (screen sleep) → 17 (beeps/vibration) → 23 (big text) → 19 (1 ⇄ 2 animation) → 20, 21 (warm-up/cool-down pictures + timers) → 26, 25, 24 → 22, 27, 28.

---

## Checked and fine
- Floating pill bottom nav: correct height, radius, shadow, selected pill.
- Today after start: Day 1, Week 1, Session A, warm-up / session / cool-down items with coloured left borders; cool-down at 45% opacity as specced.
- "Start Day 1" saves the start date and the screen switches to Day 1 straight away.
- Water "+250 ml" button and the long-press undo hint.
- Diet: Veg / Non-veg toggle, meal list with times, kcal, protein and tick circles; water schedule list.
- Workout: set counter, cue text, low-impact chip, "Done set" opens a 60 s rest ring that counts down (week 1 rest = 60 s, matches the plan).
- Progress: Day 1 vs Day 29 table, Save button, Reset with confirm.

## Not checked
- Exercise detail screen, search, catch-up flow for missed days, Day 29/30 and "Program complete" (need date changes).
- Android, small phones (iPhone SE), dark mode.

## Order to fix
16, 18, 17 (follow-along blockers) → 1, 2, 3, 4 → 5, 6, 7, 11 → 8, 9, 10 → 12–15. After each group: `flutter analyze`, run on the simulator, and re-take the screenshots into `app_screenshorts/<date>/self_training/`.
