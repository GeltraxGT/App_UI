# Self_Training — 30-Day Intense Bodyweight Plan + App Spec

This file has everything needed to build the **Self_Training** app later:

1. Your numbers (calories, protein, water)
2. The 30-day no-equipment training plan (sets, reps, rest)
3. Exercise library: how to do each move, and an image prompt for each
4. Diet plan
5. Water schedule
6. UI analysis of `Gallery_UI` + `Learning_UI`, and how to combine them
7. On-phone storage: saving ticks, day counting, next day
8. Build steps and copy-paste prompts to build the app screen by screen

> **Safety first.** At 90 kg, jumping moves load the knees and ankles. Every jump move below has a low-impact swap. Use it on any day your joints hurt. If you have heart, blood-pressure, joint or other health issues, check with a doctor before you start. Stop on chest pain, dizziness or sharp joint pain.

---

## 1. Your numbers

| Item | Value | How it was worked out |
|---|---|---|
| Height | 5'6" = 167.6 cm | |
| Weight | 90 kg | |
| BMI | **32.0** | 90 ÷ 1.676² |
| Goal weight (BMI 25) | ~70 kg | 25 × 1.676² |
| BMR (Mifflin-St Jeor, male, age 25*) | ~1,830 kcal | 10×90 + 6.25×167.6 − 5×25 + 5 |
| BMR (female formula, age 25*) | ~1,660 kcal | same, −161 instead of +5 |
| Maintenance (TDEE, training 6 days) | ~2,830 kcal (male) / ~2,575 (female) | BMR × 1.55 |
| **Daily calorie target** | **~2,300 kcal** (male) / **~2,050** (female) | TDEE − 500 |
| **Protein** | **125–140 g/day** | 1.8–2.0 g × goal weight (70 kg) — at BMI > 30 use goal weight, not current |
| Fat | 60–70 g/day | ~25–30% of calories |
| Carbs | the rest (~230–260 g male, ~190–220 g female) | fuel for training |
| **Water** | **3.2 L base + 0.5 L per workout = ~3.7 L/day** | 35 ml × 90 kg, plus training |
| Expected loss | ~0.5–1 kg/week (2–4 kg in 30 days) | 500 kcal/day ≈ 0.45 kg/week fat, plus early water weight |

\*Age and sex were not given. Change the age in the formula: every 10 years older = −50 kcal. Use the row that matches you.

**Why these numbers:** a 500 kcal deficit is the standard safe start (about 0.5 kg/week). High protein plus strength training keeps the muscle while the fat comes off, which is what makes you look *slim and muscular* rather than just smaller. Losing faster than ~1 kg/week tends to burn muscle and slow metabolism.

---

## 2. The 30-day plan

### Weekly layout (6 training days + 1 recovery)

| Day | Session | Focus | Time |
|---|---|---|---|
| Mon | **A — Push + Core** | chest, shoulders, triceps, abs | 35–45 min |
| Tue | **B — Legs + Glutes** | quads, glutes, hamstrings | 35–45 min |
| Wed | **C — HIIT Burn** | fat loss, heart, full body | 25–30 min |
| Thu | **D — Pull + Back + Core** | back, posture, abs | 35–40 min |
| Fri | **B — Legs + Glutes** | | 35–45 min |
| Sat | **C — HIIT Burn** (+ A finisher in weeks 3–4) | | 30–35 min |
| Sun | **Recovery** | 30–45 min brisk walk + 10 min stretch | 45 min |

Every session starts with the **Warm-up** and ends with the **Cool-down**.

### Progression across 30 days

| Week | Days | Sets | Rep style | Rest between sets | HIIT work / rest | Impact |
|---|---|---|---|---|---|---|
| 1 — Foundation | 1–7 | 3 | lower reps, perfect form | 60 s | 30 s / 30 s × 3 rounds | low-impact versions only |
| 2 — Build | 8–14 | 3 | +2–3 reps | 45 s | 35 s / 25 s × 4 rounds | low-impact, add jumps if joints feel fine |
| 3 — Intense | 15–21 | 4 | harder variations | 45 s | 40 s / 20 s × 4 rounds | normal versions |
| 4 — Peak | 22–28 | 4 | max-effort last set | 30–40 s | 45 s / 15 s × 5 rounds | normal versions |
| Test | 29–30 | — | Day 29: retest (see below). Day 30: recovery + photos | | | |

**Day 1 and Day 29 test** (write numbers in the app's Progress screen):
max push-ups (any version) in 1 set · max squats in 60 s · plank hold time · weight · waist at the navel · front/side photo.

### Warm-up (every day, 6 min)

| Move | Time |
|---|---|
| March in place / arm circles | 60 s |
| Bodyweight good-mornings (hip hinge) | 45 s |
| Slow air squats | 45 s |
| Inchworm walk-outs | 45 s |
| Step jacks (low-impact jumping jacks) | 60 s |
| Hip circles + leg swings | 60 s |

### Cool-down (every day, 5 min)
Hold each 30–40 s: chest-opener stretch, quad stretch (each leg), hamstring fold, child's pose, cobra, figure-4 glute stretch.

---

### Session A — Push + Core

| # | Exercise | Week 1 | Week 2 | Week 3 | Week 4 |
|---|---|---|---|---|---|
| 1 | Push-up (incline → knee → full) | 3 × 8 incline | 3 × 10 knee/incline | 4 × 8–10 full or knee | 4 × max (stop 1 before failure) |
| 2 | Pike push-up | 3 × 6 | 3 × 8 | 4 × 8 | 4 × 10 |
| 3 | Chair / bench dips | 3 × 8 | 3 × 10 | 4 × 12 | 4 × 15 |
| 4 | Plank | 3 × 20 s | 3 × 30 s | 4 × 40 s | 4 × 50 s |
| 5 | Dead bug | 3 × 8/side | 3 × 10/side | 4 × 12/side | 4 × 12/side slow |
| 6 | Bicycle crunch | 3 × 12/side | 3 × 15/side | 4 × 15/side | 4 × 20/side |
| Finisher | Shoulder-tap plank | 1 × 30 s | 1 × 40 s | 2 × 40 s | 2 × 45 s |

### Session B — Legs + Glutes

| # | Exercise | Week 1 | Week 2 | Week 3 | Week 4 |
|---|---|---|---|---|---|
| 1 | Air squat (→ pause squat wk 3–4) | 3 × 12 | 3 × 15 | 4 × 15 pause | 4 × 20 pause |
| 2 | Reverse lunge | 3 × 8/leg | 3 × 10/leg | 4 × 12/leg | 4 × 12/leg + 2 s hold |
| 3 | Glute bridge (→ single-leg wk 3–4) | 3 × 15 | 3 × 20 | 4 × 10/leg single | 4 × 12/leg single |
| 4 | Wall sit | 3 × 20 s | 3 × 30 s | 4 × 40 s | 4 × 60 s |
| 5 | Calf raise | 3 × 15 | 3 × 20 | 4 × 20 | 4 × 25 slow |
| 6 | Side-lying leg raise | 3 × 12/side | 3 × 15/side | 4 × 15/side | 4 × 20/side |
| Finisher | Squat pulses (wk 1–2) / jump squats (wk 3–4) | 30 s | 40 s | 3 × 10 jump | 3 × 12 jump |

### Session C — HIIT Burn (circuit)
Do all moves back to back using the week's work/rest timing. Rest **90 s** between rounds.

| # | Exercise | Low-impact (wk 1–2) | Full (wk 3–4) |
|---|---|---|---|
| 1 | Jumping jacks | Step jacks | Jumping jacks |
| 2 | Mountain climbers | Slow mountain climbers | Fast mountain climbers |
| 3 | Squat | Air squat | Jump squat |
| 4 | High knees | March with high knees | High knees run |
| 5 | Burpee | Step-back burpee (no jump, no push-up) | Full burpee |
| 6 | Plank jacks | Plank step-outs | Plank jacks |
| 7 | Skater | Skater step | Skater hop |

### Session D — Pull + Back + Core (no bar needed)

| # | Exercise | Week 1 | Week 2 | Week 3 | Week 4 |
|---|---|---|---|---|---|
| 1 | Superman hold | 3 × 20 s | 3 × 25 s | 4 × 30 s | 4 × 40 s |
| 2 | Prone Y-T-W raises | 3 × 6 each | 3 × 8 each | 4 × 8 each | 4 × 10 each |
| 3 | Table / under-table row (sturdy table only) | 3 × 6 | 3 × 8 | 4 × 8 | 4 × 10 |
| 4 | Reverse snow angels | 3 × 10 | 3 × 12 | 4 × 12 | 4 × 15 |
| 5 | Side plank | 3 × 15 s/side | 3 × 20 s/side | 4 × 30 s/side | 4 × 40 s/side |
| 6 | Bird dog | 3 × 8/side | 3 × 10/side | 4 × 12/side | 4 × 12/side + 2 s hold |
| 7 | Hollow hold (knees bent → straight) | 3 × 15 s | 3 × 20 s | 4 × 25 s | 4 × 30 s |

> No sturdy table? Swap the table row for **door-frame rows** (hold both sides of a door frame, lean back, pull in) or **towel rows** around a closed, solid door's handle on the hinge side.

### Rules for "intense" without getting hurt
- Last 2 reps of each set should feel hard. If they are easy, use the next harder variation.
- Rest only as long as the table says. Use the app timer.
- Sleep 7–9 hours. Muscle is built while you rest.
- Steps: aim for **8,000–10,000 steps/day** on top of training.
- Sore is normal. Sharp pain in a joint is not: swap to the low-impact version or rest.

---

## 3. Exercise library + image prompts

### Shared image style (paste this before every exercise prompt)

```
STYLE: clean flat-vector fitness illustration, one adult athlete with an average,
slightly heavy build in plain charcoal T-shirt and dark shorts, barefoot,
on a light grey mat, plain off-white (#F7F7F7) background, soft shadow under
the body, side view unless stated, two panels side by side labelled "1" (start
position) and "2" (end position), a thin lime-green (#CDE8A0) arrow showing the
direction of movement, muscles worked highlighted in soft blue (#2563EB at 40%
opacity), no text other than the panel numbers, no logos, no brand names,
square 1:1, 1024x1024.
```

Save each image as `assets/images/exercises/<id>.png` (ids below). For the HIIT moves, also make a 3-frame looping GIF if your image tool supports it.

| id | Exercise | Muscles | How to do it (cue shown in app) | Image prompt (after STYLE) |
|---|---|---|---|---|
| `pushup` | Push-up | chest, shoulders, triceps, core | Hands under shoulders, body in one straight line, lower chest to 2 fingers above floor, push away. Knees or hands-on-a-bed for easier. | `Panel 1: high plank, arms straight, body straight head to heels. Panel 2: chest lowered near the floor, elbows at 45° from the body. Highlight chest, front shoulders, triceps.` |
| `incline_pushup` | Incline push-up | chest, triceps | Hands on a bed/sofa edge, same straight body. | `Hands on the edge of a low sofa, body straight at 30° angle; panel 2 chest touches sofa edge. Highlight chest and triceps.` |
| `pike_pushup` | Pike push-up | shoulders, triceps | Hips high in an upside-down V, bend elbows to lower the head toward the floor between hands. | `Inverted V position, hips high; panel 2 head lowered toward floor between hands, elbows bent. Highlight shoulders.` |
| `chair_dip` | Chair dip | triceps, chest | Hands on a sturdy chair edge behind you, bend elbows to 90°, push up. Keep back close to chair. | `Person with hands on the front edge of a sturdy wooden chair behind them, knees bent 90°; panel 2 elbows bent 90°, hips lowered. Highlight triceps.` |
| `plank` | Plank | core, shoulders | Forearms down, elbows under shoulders, squeeze glutes, don't let hips sag. | `Single panel forearm plank, perfectly straight body line, small dashed line showing the straight back. Highlight abs.` |
| `shoulder_tap` | Shoulder-tap plank | core, shoulders | High plank, feet wide, tap opposite shoulder without rocking hips. | `High plank feet wide; panel 2 right hand touching left shoulder, hips level. Highlight core.` |
| `dead_bug` | Dead bug | deep core | Lie on back, arms up, knees at 90°; lower opposite arm and leg slowly, lower back stays on floor. | `Top-down view on back, arms vertical, knees bent 90° in the air; panel 2 right arm and left leg extended low over the floor. Highlight abs.` |
| `bicycle_crunch` | Bicycle crunch | abs, obliques | Hands by ears, bring elbow toward opposite knee, other leg straight. Slow, no neck pulling. | `On back, shoulders lifted; panel 1 right elbow to left knee, panel 2 left elbow to right knee. Highlight obliques.` |
| `squat` | Air squat | quads, glutes | Feet shoulder-width, sit hips back and down until thighs are parallel, knees follow toes, chest up. | `Front-side 3/4 view. Panel 1 standing tall, arms forward. Panel 2 thighs parallel to floor, chest up, knees over toes. Highlight quads and glutes.` |
| `jump_squat` | Jump squat | legs, power | Squat, then jump up; land soft on mid-foot straight back into the squat. | `Panel 1 bottom of squat; panel 2 in the air, legs straight, arms swung up, motion lines below feet.` |
| `reverse_lunge` | Reverse lunge | quads, glutes | Step back, both knees to 90°, back knee just above floor, push through front heel. | `Panel 1 standing; panel 2 one leg stepped back, both knees bent 90°, torso upright. Highlight front-leg glute and quad.` |
| `glute_bridge` | Glute bridge | glutes, hamstrings | On back, feet flat, push through heels to lift hips into a straight line, squeeze 1 s at top. | `On back knees bent; panel 2 hips lifted so knees-hips-shoulders form a straight line. Highlight glutes.` |
| `single_leg_bridge` | Single-leg bridge | glutes | Same as bridge with one leg straight in the air. | `Bridge position with one leg straight up in line with the thigh. Highlight working glute.` |
| `wall_sit` | Wall sit | quads | Back flat on wall, thighs parallel, knees at 90°, hold. | `Single panel, back against a plain wall, sitting at 90° with no chair. Highlight quads.` |
| `calf_raise` | Calf raise | calves | Rise onto the balls of the feet, pause, lower slowly. Hold a wall for balance. | `Side view hand on wall; panel 2 up on toes. Highlight calves.` |
| `side_leg_raise` | Side-lying leg raise | outer hip | Lie on side, top leg straight, lift to 45°, lower slowly. | `Lying on side; panel 2 top leg raised 45°. Highlight outer hip.` |
| `jumping_jack` | Jumping jack / step jack | full body, cardio | Jump feet wide while arms go overhead. Low-impact: step one foot out at a time. | `Front view. Panel 1 feet together arms down; panel 2 feet wide arms overhead. Small label-free icon of a foot stepping for the low-impact version in the corner.` |
| `mountain_climber` | Mountain climber | core, cardio | High plank, drive knees to chest one at a time, hips low. | `High plank; panel 2 right knee driven toward chest, hips level. Motion lines.` |
| `high_knees` | High knees | cardio, hip flexors | Run in place, knees to hip height, pump arms. Low-impact: march. | `Front 3/4 view, one knee up at hip height, opposite arm forward.` |
| `burpee` | Burpee | full body | Squat, hands down, step/jump back to plank, (push-up), step/jump in, stand (jump). | `Four small panels in a row numbered 1-4: squat with hands on floor, high plank, feet back in squat, standing jump with arms overhead.` |
| `plank_jack` | Plank jack | core, cardio | High plank, jump feet wide and back. Low-impact: step one foot out at a time. | `High plank from above; panel 1 feet together, panel 2 feet wide.` |
| `skater` | Skater | legs, balance, cardio | Leap/step sideways onto one leg, other leg sweeps behind, swing arms. | `Front view; panel 1 landing on right leg, left leg crossed behind; panel 2 mirror on left.` |
| `superman` | Superman | lower back, glutes | Lie face down, lift arms, chest and legs together, hold, look at the floor. | `Face down; panel 2 arms, chest and legs lifted a few cm. Highlight lower back.` |
| `ytw_raise` | Prone Y-T-W | upper back, rear shoulders | Face down, lift arms in a Y, then T, then W shape, squeeze shoulder blades. | `Top-down view face down, three small panels showing arms in Y, T and W shapes, thumbs up. Highlight upper back.` |
| `table_row` | Table row | lats, upper back, biceps | Lie under a sturdy table, grip edge, body straight, pull chest to table. | `Person lying under a sturdy wooden table holding its edge; panel 2 chest pulled up to the table, body straight. Highlight lats and biceps. Warning-free, safe sturdy table.` |
| `reverse_snow_angel` | Reverse snow angel | upper back | Face down, arms by hips, sweep arms overhead along the floor and back, hands hovering. | `Top-down face down, arrows showing arms sweeping from hips to overhead in an arc.` |
| `side_plank` | Side plank | obliques | Elbow under shoulder, body straight sideways, hips up. Knees down for easier. | `Single panel side plank on forearm, straight line from head to feet. Highlight obliques.` |
| `bird_dog` | Bird dog | core, lower back | On hands and knees, reach opposite arm and leg straight, hold 1 s, hips level. | `Panel 1 on all fours; panel 2 right arm and left leg extended level with the back.` |
| `hollow_hold` | Hollow hold | abs | On back, press lower back down, lift shoulders and legs, arms by ears. Knees bent for easier. | `Single panel banana-shaped hollow hold, lower back pressed to floor. Highlight abs.` |
| `inchworm` | Inchworm | hamstrings, warm-up | Fold forward, walk hands out to plank, walk feet to hands. | `Three panels: forward fold, walking hands out, high plank.` |

**Cover images for the app** (same STYLE line, but 16:9, 1600x900, no panels):

| id | Prompt |
|---|---|
| `cover_push` | `Athlete mid push-up, warm morning light through a window, calm living room corner, bold lime-green accent shapes.` |
| `cover_legs` | `Athlete at the bottom of a deep squat on a yoga mat, soft pink (#FDE8F0) background shapes.` |
| `cover_hiit` | `Athlete mid-burpee jump, motion blur lines, energetic blue (#7FB0E8) gradient background.` |
| `cover_back` | `Athlete in superman hold on a mat, calm lavender background.` |
| `cover_recovery` | `Athlete walking outdoors in a park at sunset, relaxed, earbuds in.` |
| `cover_diet` | `Top-down flat lay of a balanced Indian-style meal: dal, paneer or chicken, roti, rice, salad, curd, on a white plate.` |
| `cover_water` | `Clear water bottle with ml markings and a glass of water with lemon, light blue background.` |
| `avatar` | `Friendly round profile avatar of the same athlete, head and shoulders, flat vector.` |

---

## 4. Diet plan (~2,200 kcal, ~130 g protein)

Base: 4 meals + 1 snack. Swap freely inside the same row. Indian-friendly; veg and non-veg options. For the female target (~2,050), drop the evening snack or one roti.

| Meal | Time | Veg option | Non-veg option | ~kcal | ~Protein |
|---|---|---|---|---|---|
| Wake-up | 6:30 | 500 ml water + 5 soaked almonds | same | 40 | 1 g |
| Breakfast | 8:00 | Moong-dal chilla ×2 with 50 g paneer filling + green chutney, 1 cup tea no sugar | 3 eggs (2 whole + 1 white) bhurji, 2 multigrain toast | 450 | 28 g |
| Lunch | 13:00 | 1 cup dal, 100 g paneer/soya sabzi, 2 roti, salad, 1 cup curd | 150 g chicken curry (less oil), 2 roti or ¾ cup rice, salad, curd | 650 | 40 g |
| Pre-workout | 17:00 | 1 banana + black coffee or tea | same | 120 | 1 g |
| Post-workout | 18:30 | 200 g Greek yogurt / hung curd + fruit, or 1 scoop whey in water | 1 scoop whey or 4 egg whites | 200 | 25 g |
| Dinner | 20:30 | Soya chunks / tofu / chana stir-fry with veg, 1–2 roti, salad | 150 g fish/chicken grilled, veg, 1–2 roti | 600 | 38 g |
| (Optional) | 22:00 | Roasted chana handful or 1 cup milk | same | 150 | 8 g |
| **Total** | | | | **~2,200** | **~130–140 g** |

**Rules**
- Protein at every meal (25–40 g).
- Half the plate vegetables at lunch and dinner.
- Cook with 2–3 tsp oil per meal max. Oil is the hidden calorie bomb.
- No sugary drinks, juices, fried snacks, sweets. 1 "free meal" per week, not a free day.
- Fibre 30 g+/day (dal, veg, fruit, oats). Helps hunger.
- Weigh yourself same time each morning; track the **weekly average**, not daily numbers.
- If the weekly average does not drop for 2 weeks, cut 150–200 kcal (one roti or the night snack).

---

## 5. Water plan (~3.7 L/day)

| Time | Amount | Note |
|---|---|---|
| Wake up | 500 ml | |
| Mid-morning | 500 ml | |
| Before lunch | 250 ml | helps fullness |
| Afternoon | 500 ml | |
| 2 h before workout | 400 ml | |
| During workout | 150–250 ml every 15–20 min (~500 ml) | |
| After workout | 500 ml | more if very sweaty / hot day |
| Evening | 500 ml | stop ~1 h before bed |
| **Total** | **~3.7 L** | urine should be pale yellow |

App: 8 glasses of ~460 ml, or a fill-up ring that counts 250 ml taps.

---

## 6. UI analysis — Gallery_UI + Learning_UI

### What both apps share (keep exactly this so future apps match)

| Token | Value | Where it comes from |
|---|---|---|
| Background | `#FFFFFF` | both |
| Side padding | **20 px** | both (`_sidePadding = 20`) |
| Section gap | 16 (title → content), 24–28 (between sections) | both |
| Card gap | 12 px | both |
| Card radius | **24** big cards, **20** carousel cards, **16** image thumbs | both |
| Neutral card | `#F7F7F7` / `#F5F5F5` | Learning lesson card, Gallery connect card |
| Section title | 20 px, w800, `#111111` | both |
| Screen headline | 22 px, w800 | Gallery |
| Body / meta text | 14 px, `#6E6E6E` | both |
| Small caps label | 11 px, w600, letter-spacing 0.5, `#8A8A8A` | Gallery "CONNECT ACCOUNT" |
| Pastel accent cards | lime `#CDE8A0`, pink `#FDE8F0`, blue gradient `#B9D2F5 → #7FB0E8` | Learning |
| Primary accent | blue `#2563EB` | Learning progress |
| Bottom nav | **floating pill**, height 64, radius 32, white, shadow `#1F000000` blur 20 y 4, 20 px side margin, selected item `#EDEDED` pill | both |
| Top bar buttons | 48 px white circle, 1 px `#EDEDED` border, soft shadow | Learning |
| CTA button | black fill, white text, radius 20 | Learning "Start chat" |

### What each app brings

**Gallery_UI** — *browse with images*
- Horizontal carousels (`ListView` horizontal) with cards at **68–72% of screen width**, so the next card peeks in and invites a swipe.
- Full-bleed image cards with a **bottom dark gradient** (`transparent → #66000000`, stops 0.55 → 1) and a white 24 px w700 label bottom-left.
- 150×150 square tiles with a caption below ("Recently added").
- Centered screen title with a left settings circle and a balancing 40 px spacer.

**Learning_UI** — *dashboard with progress*
- Avatar + circle icon buttons top bar.
- A big **lime "today" card**: date on the left, a stack of white schedule items with a coloured left border; future items at 45% opacity.
- **Two-up row** (`Row` + 2 `Expanded`): a pink image+CTA card and a blue stat card with a **circular progress ring** and an icon in a white circle.
- **Segmented progress bar** (20 rounded segments, filled ones blue) + "x left" label.
- "View all ›" grey pill next to section titles.

### How to combine them (Self_Training)

Rule: **Learning_UI layout for "what do I do today / how am I doing"**, **Gallery_UI carousels for "browse exercises / meals"**. Same tokens everywhere.

| Screen | Pattern used | Content |
|---|---|---|
| **Home (Today)** | Learning top bar → lime today card → two-up row → segmented progress | Avatar, search, bell. Lime card: "Day 5 · Tue" + today's session items (Warm-up, B — Legs, Cool-down) with times; done items get a check, later ones at 45%. Two-up: pink **Water** card (glass image, "2.1 / 3.7 L", black "+250 ml" button) and blue **Calories** card ("1,450 / 2,200 kcal" + ring). "30-Day Program" card with **30 segments** (one per day), "25 days left". |
| **Plan** | Gallery carousels | "This week" carousel of session cover cards (Push, Legs, HIIT, Back, Recovery) with gradient + label. "Exercises by muscle" carousels (Chest, Legs, Core, Back, Cardio) of 150×150 tiles with caption. |
| **Workout player** | full-screen image + Learning stat cards | Exercise image (top, 1:1), name, "Set 2 of 4 · 12 reps", big black **Done set** button, rest timer as circular ring, "Next: Reverse lunge" row, low-impact swap chip. |
| **Exercise detail** | Gallery collection card + Learning list | Big image card, muscles chips, how-to steps (white items with coloured left border), week 1–4 sets/reps table. |
| **Diet** | Learning today card + Gallery carousel | Lime meal card for today (Breakfast/Lunch/…, eaten = check). Protein/carbs/fat as three thin segmented bars. "Meal ideas" carousel (veg / non-veg). |
| **Progress** | Learning two-up + list | Weight card with ring toward goal, streak card, Day 1 vs Day 29 test results, photo slots. |

**Bottom nav (floating pill, 4 items, icon + label like Gallery):** Today · Plan · Diet · Progress.

---

## 7. On-phone storage (the small backend)

There is no server. Everything you tick is saved **on the phone** and is still there after you close the app or restart the phone. It is only deleted if you uninstall the app or tap **Reset program**.

### What gets saved

| What | When it is saved | Example |
|---|---|---|
| Program start date | the first time you tap **Start Day 1** | `2026-12-01` |
| Each set you finish | when you tap **Done set** | Day 5, `squat`, set 3 ✓ |
| Each exercise you finish | when all its sets are done (or you tick it in the list) | Day 5, `squat` ✓ |
| Day finished | when the last exercise and the cool-down are done | Day 5 ✓ |
| Low-impact swap used | when you tap the chip | Day 5, `jump_squat → squat` |
| Water | every **+250 ml** tap (long-press to undo) | 2026-12-05: 2,750 ml |
| Meals eaten | when you tick a meal | 2026-12-05: breakfast ✓, lunch ✓ |
| Body weight | when you enter it (any day) | 2026-12-05: 88.6 kg |
| Day 1 / Day 29 test results | in the Progress form | push-ups 12, squats 38, plank 45 s, waist 102 cm |
| Settings | Settings screen | age, sex, rest-timer sound on/off |

### Where it is saved

**One JSON blob in `shared_preferences`** (Flutter's built-in key-value store: `NSUserDefaults` on iPhone, `SharedPreferences` on Android). The whole program is small (30 days, ~2–5 KB of JSON), so one key is enough. No database, no login, no internet.

```
key: "self_training_v1"
```

```json
{
  "version": 1,
  "startDate": "2026-12-01",
  "settings": { "age": 25, "sex": "male", "sound": true },
  "days": {
    "5": {
      "sets": { "squat": [true, true, true, false], "reverse_lunge": [true, true, false] },
      "done": ["warmup", "squat"],
      "swaps": { "jump_squat": "squat" },
      "finished": false
    }
  },
  "water": { "2026-12-05": 2750 },
  "meals": { "2026-12-05": ["breakfast", "lunch"] },
  "weight": { "2026-12-01": 90.0, "2026-12-05": 88.6 },
  "tests": {
    "day1":  { "pushups": 12, "squats60s": 38, "plankSec": 45, "waistCm": 102 },
    "day29": null
  }
}
```

- Days are keyed by **program day number** (1–30), so the plan ticks follow the program.
- Water, meals and weight are keyed by **calendar date**, because they are about real days.
- `version` lets a future app update change the format without losing old data.

### Day counting (what day am I on?)

```
today       = local date on the phone (no time part)
calendarDay = (today − startDate in days) + 1
```

| Situation | What the app shows |
|---|---|
| No `startDate` yet | Welcome card: **Start Day 1** button |
| `calendarDay` 1–30 | "Day N of 30" and that day's session |
| You missed days (e.g. calendar says Day 9 but Day 7 and 8 are not finished) | Today card shows **Day 9** (the program keeps moving like a real calendar) and a small banner: "2 missed days — catch up or skip". Missed days show as empty segments in the 30-day bar. |
| Catch up | Tap a missed segment to open that day and do it; it gets ticked as normal. |
| `calendarDay` > 30 | "Program complete" card with Day 1 vs Day 29 results and a **Start again** button (keeps history, sets a new `startDate`). |
| Sunday / recovery days | Still count; tick the walk + stretch to finish them. |

**Next day:** nothing has to run at midnight. The day number is worked out from the date every time the app opens or comes back to the front (`AppLifecycleState.resumed`), so after midnight it simply shows the next day. Water and meals reset by themselves because they are keyed by date.

**Streak:** count back from yesterday (or today if finished) while each day is `finished`. Shown on the Progress screen.

**Week of the program** (used to pick sets/reps/rest): `week = min(((day − 1) ~/ 7) + 1, 4)`; days 29–30 are the test/recovery days.

### The code (one small file, `lib/store.dart`)

```dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ponytail: whole state is one JSON blob in shared_preferences (~5 KB).
// Move to sqflite only if history grows past one program or needs queries.
class Store extends ChangeNotifier {
  static const _key = 'self_training_v1';
  late SharedPreferences _prefs;
  Map<String, dynamic> data = {'version': 1, 'days': {}, 'water': {}, 'meals': {}, 'weight': {}, 'tests': {}};

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_key);
    if (raw != null) data = jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _save() async {
    await _prefs.setString(_key, jsonEncode(data));
    notifyListeners();
  }

  // ---- dates ----
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static String dateKey(DateTime d) => _dateOnly(d).toIso8601String().substring(0, 10);
  DateTime? get startDate => data['startDate'] == null ? null : DateTime.parse(data['startDate']);

  /// 0 = not started, 1..30 = program day, 31+ = finished.
  int get currentDay {
    final s = startDate;
    if (s == null) return 0;
    return _dateOnly(DateTime.now()).difference(s).inDays + 1;
  }

  int weekOf(int day) => ((day - 1) ~/ 7 + 1).clamp(1, 4);

  Future<void> start() { data['startDate'] = dateKey(DateTime.now()); return _save(); }

  // ---- ticks ----
  Map<String, dynamic> _day(int d) =>
      (data['days'] as Map).putIfAbsent('$d', () => {'sets': {}, 'done': [], 'swaps': {}, 'finished': false});

  Future<void> tickSet(int day, String exId, int setIndex, int totalSets) {
    final sets = (_day(day)['sets'] as Map).putIfAbsent(exId, () => List.filled(totalSets, false)) as List;
    sets[setIndex] = !(sets[setIndex] as bool);
    final done = _day(day)['done'] as List;
    done.remove(exId);
    if (sets.every((s) => s == true)) done.add(exId);
    return _save();
  }

  Future<void> finishDay(int day) { _day(day)['finished'] = true; return _save(); }
  bool isFinished(int day) => (data['days'] as Map)['$day']?['finished'] == true;
  List<int> missedDays() => [for (var d = 1; d < currentDay && d <= 30; d++) if (!isFinished(d)) d];

  int get streak {
    var d = isFinished(currentDay) ? currentDay : currentDay - 1, n = 0;
    while (d >= 1 && isFinished(d)) { n++; d--; }
    return n;
  }

  // ---- water / meals / weight (by date) ----
  int get waterToday => (data['water'] as Map)[dateKey(DateTime.now())] ?? 0;
  Future<void> addWater(int ml) {
    final k = dateKey(DateTime.now());
    (data['water'] as Map)[k] = (waterToday + ml).clamp(0, 10000);
    return _save();
  }

  Future<void> toggleMeal(String meal) {
    final list = (data['meals'] as Map).putIfAbsent(dateKey(DateTime.now()), () => []) as List;
    list.contains(meal) ? list.remove(meal) : list.add(meal);
    return _save();
  }

  Future<void> logWeight(double kg) { (data['weight'] as Map)[dateKey(DateTime.now())] = kg; return _save(); }

  Future<void> reset() { data = {'version': 1, 'days': {}, 'water': {}, 'meals': {}, 'weight': {}, 'tests': {}}; return _save(); }
}
```

Wiring in `main.dart`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store();
  await store.load();
  runApp(SelfTrainingApp(store: store));
}
```

- Screens rebuild with `ListenableBuilder(listenable: store, builder: ...)`. No Provider/Riverpod/Bloc needed.
- In the shell, add a `WidgetsBindingObserver` and call `setState` on `AppLifecycleState.resumed`, so the day number refreshes after midnight.
- Add the package: `flutter pub add shared_preferences`.

### One check (`test/store_test.dart`)

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:self_training/store.dart';

void main() {
  test('day count, ticks, streak, water persist', () async {
    final start = DateTime.now().subtract(const Duration(days: 4)); // today = Day 5
    SharedPreferences.setMockInitialValues({});
    final s = Store();
    await s.load();
    s.data['startDate'] = Store.dateKey(start);
    expect(s.currentDay, 5);
    expect(s.weekOf(5), 1);
    expect(s.weekOf(29), 4);

    await s.tickSet(5, 'squat', 0, 2);
    await s.tickSet(5, 'squat', 1, 2);
    expect((s.data['days']['5']['done'] as List).contains('squat'), true);

    for (final d in [3, 4]) { await s.finishDay(d); }
    expect(s.streak, 2);          // Day 5 not finished yet → count from Day 4
    expect(s.missedDays(), [1, 2]);

    await s.addWater(250);
    final reloaded = Store();
    await reloaded.load();        // same mock prefs → data survived
    expect(reloaded.waterToday, 250);
  });
}
```

### Privacy
- Nothing leaves the phone. No account, no analytics.
- Optional later: **Export** button that shares the JSON file (backup or move to a new phone) and **Import** to restore it. Skipped for v1; add when someone changes phones.

---

## 8. How to build it (when you are ready)

### Folder layout

```
apps/Self_Training/
  exercise.md              ← this file
  pubspec.yaml
  lib/
    main.dart              ← app, theme tokens, nav shell
    data.dart              ← const lists: exercises, sessions, 30-day schedule, meals
    store.dart             ← on-phone storage + day counting (section 7)
    screens/               ← today, plan, workout, exercise_detail, diet, progress
  assets/images/
    exercises/<id>.png     ← 31 exercise images (section 3)
    covers/<id>.png        ← cover images
```

Keep it simple: no state-management package, no server. Plan data is `const` Dart lists. Everything you tick is saved on the phone by `store.dart` using `shared_preferences` (the only extra package), see section 7.

### Steps

1. `cd apps && flutter create --org com.geltrax --project-name self_training Self_Training` (keeps this md file).
2. Generate the images from section 3 and drop them into `assets/images/exercises/` and `assets/images/covers/`.
3. Add to `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/images/exercises/
       - assets/images/covers/
   ```
4. Paste the build prompts below one at a time into Claude Code, run the app after each, fix, then move on.
5. Take screenshots into `app_screenshorts/<date>/self_training/` like the other apps.

### Build prompts (copy-paste in order)

**Prompt 1 — skeleton + tokens**
```
In apps/Self_Training, read exercise.md sections 6 and 7. Replace lib/main.dart with a
MaterialApp (Material 3, white background) and a shell with a floating pill bottom nav
(height 64, radius 32, 20 px side margin, shadow #1F000000 blur 20 y 4, selected item
#EDEDED pill, icon + label) with 4 tabs: Today, Plan, Diet, Progress, using IndexedStack.
Put the design tokens from the table in section 6 in one small `T` class
(colours, 20 px padding, radii 24/20/16). Placeholder screens for now. Run analyze.
```

**Prompt 2 — data**
```
Create lib/data.dart from exercise.md sections 2, 3 and 4: an Exercise class
(id, name, muscles, cue, image path, lowImpactSwap), a Session class (A/B/C/D/Recovery
with exercise ids and per-week sets/reps/rest from the tables), a 30-day schedule list
following the weekly layout and Day 1 / Day 29 tests, and a Meal list. All const.
```

**Prompt 2b — on-phone storage**
```
Read exercise.md section 7. Run `flutter pub add shared_preferences`. Create
lib/store.dart and test/store_test.dart exactly as written there, wire Store into
main() and the shell (ListenableBuilder + refresh on AppLifecycleState.resumed so the
day number moves after midnight). Run flutter test. Every tick, water tap, meal,
weight and test result in later prompts must go through Store.
```

**Prompt 3 — Today screen**
```
Build the Today screen exactly like apps/Learning_UI layout (read its main.dart):
avatar + search + bell top bar; lime #CDE8A0 card with today's day number and
session items (white cards, coloured left border, done = check, later = 45% opacity);
two-up row: pink Water card (+250 ml black button, x / 3.7 L) and blue gradient
Calories card with circular ring; then a "30-Day Program" card with 30 segments
filled for finished days, empty for missed days (tap to catch up), and "N days left".
If not started: "Start Day 1" card. If days were missed: "N missed days" banner.
If day > 30: "Program complete" card. All state from Store (section 7).
Responsive: use Expanded, no fixed widths except images.
```

**Prompt 4 — Plan screen**
```
Build the Plan screen using apps/Gallery_UI patterns (read its main.dart): "This week"
horizontal carousel of session cover cards at 72% screen width, 180 high, bottom
gradient transparent→#66000000 with white label; then one carousel per muscle group
of 150×150 exercise tiles with caption. Tapping a tile opens Exercise detail;
tapping a session opens the Workout player.
```

**Prompt 5 — Workout player + Exercise detail**
```
Workout player: steps through the session for the current week: 1:1 image, name,
"Set x of y · reps", big black "Done set" button, then a rest countdown shown as a
circular ring (seconds from the week's rest value), "Next:" row, and a
"Low-impact" chip that swaps to the easier move. Warm-up first, cool-down last.
Each "Done set" calls Store.tickSet; on finish call Store.finishDay.
Use the week from Store.weekOf(day) to pick sets/reps/rest. Exercise detail: big image card, muscle chips,
how-to cue, week 1–4 table.
```

**Prompt 6 — Diet + Progress**
```
Diet: lime card with today's meals (tap to mark eaten), three thin segmented bars for
protein / carbs / fat targets from exercise.md section 1, and a veg / non-veg meal
ideas carousel. Progress: two-up row (weight with ring toward 70 kg goal, streak days),
a form for the Day 1 and Day 29 test numbers, a weight log, and a "Reset program"
button with a confirm dialog. All saved through Store.
```

**Prompt 7 — check**
```
Run flutter analyze, then run on the iPhone 17 Pro simulator, screenshot every tab
into app_screenshorts/<today>/self_training/, and fix any overflow or cropped images
(use alignment on BoxFit.cover so faces/bodies are not cut).
```

---

## 9. Sources

- Protein: [StrengthLog protein calculator](https://www.strengthlog.com/protein-calculator/), [NASM — protein for weight loss](https://blog.nasm.org/nutrition/how-much-protein-should-you-eat-per-day-for-weight-loss), [NASM — protein quality and timing](https://blog.nasm.org/nutrition/protein-quality-quantity-and-timing/)
- Calorie deficit / safe rate: [Harvard Health — calorie deficit explained](https://www.health.harvard.edu/weight-loss/calorie-deficit-explained-is-it-a-safe-sustainable-approach-to-weight-loss), [Harvard Health — realistic rate of weight loss](https://content.health.harvard.edu/blog/what-does-a-healthy-realistic-rate-of-weight-loss-look-like-and-why-does-it-matter), [Cleveland Clinic — calorie deficit](https://health.clevelandclinic.org/calorie-deficit), [NASM — safe weight loss](https://blog.nasm.org/fitness/help-clients-with-safe-and-healthy-weight-loss), [UH Hospitals — calorie deficit guide](https://uhhospitals.org/blog/articles/2026/05/a-safe-guide-to-eating-in-a-calorie-deficit)
- Water: [Gatorade Performance Partner — hydration](https://performancepartner.gatorade.com/interactive/female-athlete-toolkit/Hydration), [Omni water intake calculator](https://omnicalculator.com/health/water-intake), [Nike — how much water](https://www.nike.com/au/a/how-much-water-to-drink-daily)
- Bodyweight HIIT: [Sweat — beginner HIIT](https://sweat.com/blogs/fitness/hiit-workout), [Coach — home HIIT](https://www.coachweb.com/home-workouts/8617/home-hiit-workout), [Sportskeeda — HIIT for overweight beginners](https://www.sportskeeda.com/health-and-fitness/5-hiit-exercises-overweight-beginners), [Fitness Volt — 12-week bodyweight plan](https://fitnessvolt.com/best-12-week-bodyweight-training-plan/), [Tom's Guide — 20-min bodyweight workout](https://www.tomsguide.com/wellness/fitness/forget-weights-this-20-minute-bodyweight-workout-strengthens-your-muscles-and-boosts-your-metabolism)

*This is general fitness information, not medical advice.*
