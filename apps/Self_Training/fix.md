# Self_Training — Open Fix List

Re-checked on **2026-11-30** after pulling `ff0d7c6` ("Fix Self_Training per fix.md"). Ran on the **iPhone 17 Pro simulator** and read the code.

- `flutter analyze`: no issues
- `flutter test`: all pass (2 golden tests **skipped** on macOS, see #C)
- Screenshots: `app_screenshorts/2026-11-30/self_training/recheck/`

**Fixed and removed from this list (25 of 28):** 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 14, 15, 16, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28.
Checked on the simulator: 1–9, 11, 12, 14–16, 19, 20, 22, 23, 27. Checked in code only: 18, 21, 24, 25, 26, 28.

**Also fixed after that check:** A (real beep sounds via `audioplayers`, plays with the silent switch on) and D ("Done set" / timers pinned to the bottom, image capped at 30% of screen height). Both checked on the simulator; beep loudness still needs a real iPhone.

What's left: 2 old items only partly fixed (B, C) and 6 new issues (E–J).

---

## Summary

| # | P | Screen | Problem | File |
|---|---|---|---|---|
| E | P2 | Today | Warm-up shows a ✓ before you've done it | `lib/screens/today.dart` (`done: hasTicks \|\| finished`) |
| F | P2 | All | Text buttons are mauve/purple, not the app's black/blue | `lib/main.dart` theme |
| B | P2 | Images | Pictures still don't all match (different characters, inchworm has 6 panels) | `assets/images/` |
| G | P3 | Workout | Tempo animation shows panel edges and the "1"/"2" numbers | `lib/screens/workout.dart:1414` |
| H | P3 | Today | Calories card has a big empty middle | `lib/screens/today.dart` calories card |
| I | P3 | Progress | Weight ring touches the "Tap to log weight" text | `lib/screens/progress.dart` weight card |
| J | P3 | Progress | Test result boxes are blank with no hint | `lib/screens/progress.dart:299` |
| C | P3 | Tests | Golden tests are skipped on macOS instead of fixed | `test/widget_test.dart:250` |

---

## Details and fixes

### E. P2 — Warm-up ticked without doing it (new; #8 left this part)
**Seen:** after doing one push-up set, Today shows Warm-up with a green ✓ (`recheck/` Today after workout). Code: `done: hasTicks || finished`, so any tick of the day marks warm-up done.
**Fix:** save it for real. In the player, when the last warm-up move completes, call `store.tickExercise(day, 'warmup')`. On Today use `done: store.isDone(day, 'warmup') || finished`. "Skip warm-up" must **not** tick it.

### F. P2 — Off-theme purple text buttons (new)
**Seen:** "Follow the tempo", "How to do it", "Pause", "Skip warm-up", "+ 15 s" are mauve. That comes from `ColorScheme.fromSeed(seedColor: Colors.black)`, which builds a purple-ish M3 palette.
**Fix (one place, `lib/main.dart` theme):**
```dart
textButtonTheme: TextButtonThemeData(
  style: TextButton.styleFrom(foregroundColor: T.ink,
    textStyle: const TextStyle(fontWeight: FontWeight.w700)),
),
```
Or give `colorScheme` an explicit `primary: T.blue`.

### B. P2 — Images still don't match (was #10, partly fixed)
**Seen:** six images were redone, but:
- Covers and avatar show a dark-skinned man with curly hair; the exercise images show a lighter man with straight hair.
- `inchworm.png` has 6 small panels (tiny in the warm-up list); others have 2.
- Panel numbers are still different sizes and places across images.
**Fix:** pick **one** character and add this to the STYLE line in `exercise.md` §3, then regenerate the odd ones (start with `inchworm`, `avatar`, the 7 covers):
```
same character in every image: short dark curly hair, light stubble, medium-brown skin,
charcoal T-shirt, black shorts, barefoot; exactly two panels; panel numbers "1" and "2"
in 48 px dark grey in the top-left of each panel; 1600x1600.
```

### G. P3 — Tempo crop shows panel edges (new)
**Seen:** in tempo mode each half shows a white vertical divider strip on both sides and the panel number at the bottom (`recheck/04_tempo.png`).
**Fix:** crop each half a little inside the panel: use `Alignment(-0.52, 0)` / `Alignment(0.52, 0)` with `widthFactor: 0.46` instead of 0.5, and clip the bottom 10% so the number is hidden.

### H. P3 — Empty Calories card (new, side effect of #7)
**Seen:** now that both cards are equal height, the blue card has ~150 px of empty space between the text and the ring.
**Fix:** use the space: add a thin protein bar (`LinearProgressIndicator`, protein / 130) and "Log a meal ›" text that opens the Diet tab. Or put the ring in the middle with `MainAxisAlignment.spaceBetween`.

### I. P3 — Weight ring touches its text (new)
**Fix:** `SizedBox(height: 12)` between "Tap to log weight" and the ring, or ring size 72 instead of 88.

### J. P3 — Blank test boxes (new)
**Fix:** `hintText: '—'`, `keyboardType: TextInputType.number`, and a unit suffix (`suffixText: 's'` / `'cm'`).

### C. P3 — Golden tests skipped, not fixed (was #13, partly fixed)
**Seen:** `goldenSkip = !Platform.isLinux`, so on this Mac the two screenshot tests never run and can't catch layout breaks.
**Fix:** either regenerate on the Mac and drop the skip:
```bash
flutter test --update-goldens test/widget_test.dart
```
or keep them Linux-only and run them in GitHub Actions (`ubuntu-latest`) on every push.

---

## Not checked yet
- Full HIIT day (Session C) on the simulator, cool-down timer, left/right switching, the 5 s "Get ready" ring: done in code, not watched.
- Screen staying on (wakelock) and timers after locking: needs a **real iPhone**.
- Exercise detail, search, missed-day catch-up, Day 29/30, small phones (iPhone SE), dark mode.

## Order to fix
E, F → B → G, H, I, J → C.
