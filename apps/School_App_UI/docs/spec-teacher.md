# Teacher screens build spec — T-07, T-08, T-10

Build spec for the three teacher screens missing from the School_App_UI
Flutter app. The builder implements these in
`~/workspace/App_UIs/apps/School_App_UI/lib/main.dart`, following the
existing teacher screens. This file is the spec only — it changes no code.

## Sources (in authority order)

1. Figma teacher scripts — `~/workspace/figma-teacher/batch1.js`,
   `batch2.js`, `batch3.js`, `batch4.js`, `helper.js`, `prototype.js`
   (identical content is merged into
   `~/workspace/App_UIs/figma-plugin/code.js`, 1,162 lines). Figma governs
   layout, copy, and mock data. Every string and number below is quoted
   from these scripts unless marked otherwise.
2. `~/workspace/App_UIs/apps/School_App_UI/DESIGN_TOKENS.md` — token hex
   values, quoted verbatim in §1.
3. `~/workspace/work/Simpedu_AppW` (`lib/features/teacher/screens/`,
   `lib/features/teacher/data/teacher_repository.dart`,
   `lib/core/network/demo_backend.dart`) — the earlier Flutter app that
   already implements these three screens against a demo backend. Used
   ONLY where the Figma scripts are silent (behaviour of a button, what a
   form contains). Disagreements are listed in §8.
4. The existing School_App_UI Flutter app
   (`lib/main.dart`, 7,144 lines, read-only for this spec) — governs house
   style: single-file screens, `TeacherData` shared mock data, `AppColors`
   / `TeacherColors`, the 5-tab teacher shell, pushed screens with an
   `AppBar` back button.

## Conventions used in this spec

- All frames are **390 × 844**, page background, content margin 20 on both
  sides (content width 350), vertical gap 16 between sections.
- Type is Inter. Sizes/weights are given exactly as the scripts state them
  (e.g. "24 Bold" = 24pt Bold).
- "Not specified in design" means no Figma script states it — the builder
  follows the Simpedu_AppW behaviour noted, or the existing app pattern,
  and must not invent new copy.
- Figma class naming is "Class 8A"; the Flutter app uses Roman numerals
  ("Class VIII-A"). **Builder uses the app's style (VIII-A) everywhere.**
- Figma teacher screens use a 5-student sample (Aarav, Diya, Kabir, Ananya,
  Rohan). The app's `TeacherData` roster has 42 students with different
  roll numbers. **Builder uses `TeacherData` roster order and roll numbers,
  not Figma's rolls** (see §2).

---

## 1. Shared foundations

### 1.1 Tokens — Figma values (from DESIGN_TOKENS.md) and app equivalents

The existing Flutter teacher screens do NOT use the Figma indigo palette:
they use the app's cream/brown palette. The builder must use the **app
column** so the new screens match the screens already in the app; the
Figma column is quoted here because the spec was asked to quote it, and so
the mapping is explicit.

| Role | Figma token (hex) | App equivalent (lib/main.dart) |
|---|---|---|
| Page background | `page` `#F6F5F1` | `AppColors.paper` `#FBF6EC` |
| Card surface | `surface` `#FFFFFF` | `AppColors.card` `#FFFFFFFF` |
| Primary text | `ink` `#1C1B22` | `AppColors.ink` `#2B2620` |
| Secondary text | `sec` `#6E6E66` | `AppColors.muted` `#8A7F70` |
| Tertiary text | `ter` `#8F8F86` | `AppColors.muted` `#8A7F70` |
| Border / divider | `out` `#E8E6E0`, `outs` `#D8D8D1` | `AppColors.line` `#E5DCCB` |
| Black CTA | `black` `#111111` | `AppColors` black button `#111111` (same) |
| Brand / active nav | `ind600` `#434ED8`, `ind500` `#5B67E8` | `TeacherColors.brown` `#8B5E34` (teacher accent) |
| Active nav pill bg | `indsoft` `#EEF0FE` | `TeacherColors.brownSoft` `#F3E8D8` |
| Brand gradient (heroes, primary buttons) | `g1 → g2` `#3B82F6 → #8B5CF6` | App has no gradient token; Figma gradient is quoted per-screen in §6 and the builder keeps it for the T-10 hero (see note in §6) |
| Success bg / text | `oksoft` `#DDF3E4` / `onok` `#116B3B` | `TeacherColors.greenSoft` `#E3F2E4` / `TeacherColors.green` `#4C9A52` |
| Warning bg / text | `warnsoft` `#FDEFD3` / `onwarn` `#92400E` | `AppColors.amberSoft` `#FBF0D3` / `AppColors.amber` `#D99A2B` |
| Error bg / text | `errsoft` `#FDE4E2` / `onerr` `#B42318` | `AppColors.roseSoft` `#FBE3DC` / `AppColors.rose` `#D96C4F` |
| Info bg / text (Uploading pill) | `indsoft` `#EEF0FE` / `onind` `#2F3594` | `AppColors.blueSoft` `#E3EBF7` / `AppColors.blue` `#5B7DB8` |
| Neutral pill bg / text | `#E8E6E0` / `#6E6E66` | `AppColors.line` `#E5DCCB` / `AppColors.muted` `#8A7F70` |
| Error solid (Sign out) | `err` `#D92D20` | `AppColors.rose` `#D96C4F` is the app's red; Figma's `#D92D20` is quoted in §6 — builder keeps `#D92D20` for the Sign out button (no app token matches it) |

Type scale (DESIGN_TOKENS.md): Inter, 28 / 24 / 20 / 16 / 14 / 12.
Screen header: 24 Bold ink + 14 Regular secondary below it.

### 1.2 Shared Figma builders (helper.js) — geometry the builder reproduces

- `screenT` frame: vertical auto-layout, padding 20 all sides, gap 16,
  corner radius 32, clips content.
- `head(title, sub)`: title 24 Bold `#1C1B22`, subtitle 14 Regular
  `#6E6E66`, 4pt gap between them. Used by T-07 and T-08. T-10 has no
  header (starts with the hero).
- `cardT`: white card, radius 24, 1px `#E8E6E0` border, padding 16, gap 12.
- `studRow`: white card, radius 24, 1px `#E8E6E0` border, padding
  16 horizontal / 14 vertical, gap 12, vertically centred. Left: 40×40
  circular initials avatar (initials 14 Semi Bold). Middle: name 16 Semi
  Bold `#1C1B22`, sub-line 12 Regular `#6E6E66`, 2pt gap. Right: whatever
  the screen passes (pill + button stack).
- `pill(text, bg, fg)`: padding 12 horizontal / 6 vertical, radius 999,
  text 12 Semi Bold.
- `blackBtn`: full-width, `#111111`, radius 999, padding 20 horizontal /
  16 vertical, label 16 Semi Bold white, centred.
- `bottomNavT` (teacher tabs: Home / Attendance / Homework / More):
  floating pill, white 96% opacity, radius 999, shadow black 12% y8
  blur 24; active tab has `#EEF0FE` pill + `#434ED8` dot + 11 Semi Bold
  `#2F3594` label; inactive dot `#D8D8D1`, label `#6E6E66`.
- **None of T-07, T-08, T-10 has a bottom nav in Figma.** They are reached
  from T-01 / T-11 and are pushed screens. In the Flutter app that means:
  pushed via `onPush`, with the app's standard `AppBar` back button —
  Figma gives T-07/T-08 no back header (`head`, not `backHead`), so the
  app's AppBar supplies the back affordance.

### 1.3 Avatar colours in the Figma teacher rows

In T-07 and T-08 every student avatar is the same: background `#E0E4FD`
(sky), foreground `#2F3594` (onind), initials = first letters of first +
last name (single-name students get one letter, e.g. "K" for Kabir).
This differs from T-02/T-06, where avatar colours vary per student.
Builder reproduces the uniform `#E0E4FD` / `#2F3594` for T-07/T-08.
In the app, map sky → `AppColors.blueSoft` `#E3EBF7` and onind →
`AppColors.blue` `#5B7DB8` (same mapping as the info pill).

---

## 2. Data decisions (read before building)

These are the points where the Figma design and the existing app disagree.
The decisions below are the spec; the builder does not re-decide them.

1. **Teacher persona — Figma says "Ms. Priya Nair", the app says
   "Ms. Sharma".** Figma T-01 hero ("Good morning, Ms. Nair") and T-10
   ("Ms. Priya Nair", "Class Teacher · 8A", classes "8A, 8B", subjects
   "Mathematics, Science", phone "+91 98765 43210", email
   "priya.nair@greenwood.edu") describe Priya Nair. The Flutter app's
   teacher is Ms. Sharma, Class Teacher VIII-A (README; TeacherHomeScreen;
   `teacher_portrait.jpg` is her watercolor portrait). **Builder keeps the
   app's Ms. Sharma persona.** Consequences:
   - T-10 hero name is "Ms. Sharma" (app), not "Ms. Priya Nair" (Figma).
   - The Figma email `priya.nair@greenwood.edu` belongs to the Priya Nair
     name and must NOT be copied for Ms. Sharma. No Sharma email exists in
     any source — **email value for Ms. Sharma is "not specified in
     design"**; the builder leaves the Email row out unless the user
     supplies one. Do not invent `sharma@greenwood.edu` or similar.
   - T-10 "Classes" row: Figma says "8A, 8B". The app's teacher has four
     classes (VIII-A, VIII-B, VII-A, VII-B — `TeacherData.myClasses`).
     Builder shows the app's class list.
   - T-10 "Subjects" row: Figma says "Mathematics, Science". No subject
     list for Ms. Sharma exists in the app — **"not specified in design"
     for the app persona**; keep the Figma value only if the user confirms
     Ms. Sharma teaches Maths + Science. Default: keep the row with the
     Figma value and flag it in the build report.
   - Phone "+91 98765 43210" is demo data reused across roles (it is also
     the parent Rajesh Sharma's phone in P-18). Keep it verbatim.
2. **Class naming:** Figma "Class 8A" → app "Class VIII-A" everywhere,
   including the T-07 subtitle ("Class VIII-A · November") and the T-08
   picker ("Class VIII-A").
3. **Roster scale and roll numbers:** Figma rows cover 5 sample students
   with Figma rolls (Aarav Sharma Roll 1, Diya Sharma Roll 2, Kabir Roll 3,
   Ananya Roll 4, Rohan Roll 5). The app's `TeacherData.students` is a
   42-student roster with different rolls (Kabir Singh roll 1, Ananya Patel
   roll 2, Vihaan Gupta roll 3, Aarav Sharma roll 4, Diya Verma roll 5…;
   Riya Mehta roll 12). **Builder uses `TeacherData` names and rolls.**
   The Figma 5 rows below are therefore templates: the first five roster
   students in `TeacherData` order take the Figma statuses/buttons in the
   order listed, and the builder extends the same per-student fee/photo
   status to the full roster via new `TeacherData` maps (see each screen).
   Figma's bare first names ("Kabir", "Ananya", "Rohan") become the full
   roster names (Kabir Singh, Ananya Patel, Rohan Khanna).
4. **Figma totals do not reconcile with the visible rows.** T-07 shows
   Collected ₹1,20,000 and Pending ₹45,000, but only 5 rows are drawn and
   only two of them are Paid at ₹2,500 each. The totals are class-level
   values for all 42 students, not sums of the visible rows. **Builder
   keeps the Figma totals as the displayed values** (they are the design's
   numbers) and does not try to make 5 rows add up to them. If the builder
   extends fee status to all 42 students, the tiles stay hardcoded to the
   Figma totals until the user supplies real per-student fee data.
5. **Month:** T-07 subtitle month is "November". Keep verbatim.

---

## 3. T-07 — Fee collection

Frame name: `T-07 · Teacher — Fee collection`. Size 390 × 844.
No bottom nav. No back header in Figma (app AppBar supplies back).
Entry points (prototype.js): T-01 quick action "Fee collection",
T-11 menu "Fee collection".

### 3.1 Sections top-to-bottom

1. **Header** (`head`): title "Fee collection", 24 Bold ink; subtitle
   "Class 8A · November" → app style "Class VIII-A · November",
   14 Regular secondary.
2. **Summary tiles** (horizontal row, gap 12, two equal-width tiles;
   each tile: padding 16, radius 24, gap 4):
   - Collected tile: background mint `#DDF3E4` (app: `TeacherColors.greenSoft`
     `#E3F2E4`). Label "Collected", 12 Semi Bold `#116B3B` (app:
     `TeacherColors.green` `#4C9A52`). Value "₹1,20,000", 20 Bold `#116B3B`
     (app: green).
   - Pending tile: background amber `#FDEFD3` (app: `AppColors.amberSoft`
     `#FBF0D3`). Label "Pending", 12 Semi Bold `#92400E` (app:
     `AppColors.amber` `#D99A2B`). Value "₹45,000", 20 Bold `#92400E`
     (app: amber).
3. **Student rows** (`studRow`, §1.2; avatar uniform sky/onind for all):
   right side is a vertical stack, gap 6, centred: status pill on top,
   black "Record" button underneath **only on Pending rows**.

| # | Name (app roster) | Sub-line (verbatim Figma) | Status pill (Figma bg / text) | Button |
|---|---|---|---|---|
| 1 | Aarav Sharma (roll 4) | `Class 8A · ₹2,500` → app: `Class VIII-A · ₹2,500` | Paid — `#DDF3E4` / `#116B3B` | — |
| 2 | Diya Sharma → app: Diya Verma (roll 5) | `Class 8A · ₹2,500 due` → app: `Class VIII-A · ₹2,500 due` | Pending — `#FDEFD3` / `#92400E` | Record (black) |
| 3 | Kabir → app: Kabir Singh (roll 1) | `Class 8A · ₹2,500 due` → app: `Class VIII-A · ₹2,500 due` | Pending — `#FDEFD3` / `#92400E` | Record (black) |
| 4 | Ananya → app: Ananya Patel (roll 2) | `Class 8A · ₹2,500` → app: `Class VIII-A · ₹2,500` | Paid — `#DDF3E4` / `#116B3B` | — |
| 5 | Rohan → app: Rohan Khanna (roll 8) | `Class 8A · ₹1,000 due` → app: `Class VIII-A · ₹1,000 due` | No record — `#E8E6E0` / `#6E6E66` | — |

   "Record" button: background `#111111`, radius 999, padding 14
   horizontal / 8 vertical, label "Record", 12 Semi Bold white.
   Row order in the spec table is Figma's order (Aarav, Diya, Kabir,
   Ananya, Rohan); the builder maps these statuses onto the first five
   `TeacherData` roster entries in that order and extends the pattern to
   the full roster (see §2 point 3). **Figma inconsistency to reproduce,
   not fix:** row 5's sub-line says "₹1,000 due" but its pill is
   "No record" (not "Pending") and it has no Record button.

### 3.2 Behaviour

- **"Record" button — not specified in design.** No prototype link leaves
  T-07 and no Figma script defines what Record does. Follow
  Simpedu_AppW (`teacher_fee_collection_screen.dart`): tapping Record (or
  the row) opens a **Record payment** form for that student — fields:
  "Amount (₹)" (hint "e.g. 2500", numeric, must be > 0), "Payment method"
  dropdown (Cash, UPI, Bank transfer, Cheque, Card, Online), "Remarks
  (optional)" (hint "Receipt note"), black "Record payment" CTA; on
  success show snackbar "Payment recorded." and refresh that student's
  status to Paid. In this mock-data app there is no backend: the form
  updates the local `TeacherData`-backed fee status in memory (same
  pattern as the existing Mark Attendance / Enter Marks screens, which
  mutate local state and save). The form itself is new UI — no Figma
  frame exists for it.
- **Class selection — not specified in design.** Figma hardcodes
  "Class 8A · November" with no picker. Simpedu_AppW has a class
  dropdown above the summary tiles. The existing Flutter app already has
  a class-picker pattern (`TeacherAttendanceScreen` class/date pickers).
  Builder adds the same class picker used by TeacherAttendanceScreen so
  the screen works for all 8 classes; the subtitle updates to the picked
  class. This is an AppW-pattern addition, not a Figma element — flag it
  in the build report.
- **Tapping a row:** Figma wires no link. Simpedu_AppW makes the whole
  row tappable and opens the same Record payment form (only meaningful
  for Pending rows). Builder: rows with a Record button open the form on
  row tap; Paid / No-record rows are not tappable. (If the builder
  prefers strict Figma, row tap does nothing — either is acceptable, but
  say which was built.)

### 3.3 Images / icons

None. Initials avatars only (AS, DV, KS, AP, RK after the app-name
mapping). No new asset needed; nothing in `assets/images/` applies.

---

## 4. T-08 — Capture photos

Frame name: `T-08 · Teacher — Capture photos`. Size 390 × 844.
No bottom nav. No back header in Figma (app AppBar supplies back).
Entry points (prototype.js): T-01 quick action "Capture photo",
T-11 menu "Capture photos".

### 4.1 What the frame actually shows (read this first)

**There is no camera UI on this frame.** No viewfinder, no shutter
button, no photo grid, no thumbnails, no image previews. The frame is a
per-student **status list** for ID photos, exactly like T-07 is a
per-student status list for fees. "Capture" is a per-row button, not a
camera screen. The builder implements it as a mock list; a real camera is
explicitly out of scope for this screen (see §4.3).

### 4.2 Sections top-to-bottom

1. **Header** (`head`): title "Capture photos", 24 Bold ink; subtitle
   "Student ID photos", 14 Regular secondary.
2. **Class picker card**: white card, radius 24, 1px `#E8E6E0` border,
   padding 16 horizontal / 14 vertical, gap 12, vertically centred.
   Left text stack (gap 2): "Class", 12 Regular `#6E6E66`; "Class 8A"
   → app: "Class VIII-A", 16 Semi Bold `#1C1B22`. Right: chevron "›",
   24 Semi Bold `#6E6E66`. Figma wires no tap target from this card
   (no prototype link). Behaviour is not specified in design — see §4.3.
3. **Student rows** (`studRow`, §1.2; avatar uniform sky/onind for all):
   right side is a vertical stack, gap 6, centred: status pill on top,
   action button underneath (except Uploading, which has no button).

| # | Name (app roster) | Sub-line (verbatim Figma) | Status pill (Figma bg / text) | Button |
|---|---|---|---|---|
| 1 | Aarav Sharma (roll 4) | `Roll 1 · 8A` → app: `Roll 4 · VIII-A` | Uploaded — `#DDF3E4` / `#116B3B` | Retake (white outline) |
| 2 | Diya Sharma → app: Diya Verma (roll 5) | `Roll 2 · 8A` → app: `Roll 5 · VIII-A` | Pending — `#FDEFD3` / `#92400E` | Capture (black) |
| 3 | Kabir → app: Kabir Singh (roll 1) | `Roll 3 · 8A` → app: `Roll 1 · VIII-A` | Uploading — `#EEF0FE` / `#2F3594` | — (none while uploading) |
| 4 | Ananya → app: Ananya Patel (roll 2) | `Roll 4 · 8A` → app: `Roll 2 · VIII-A` | Failed — `#FDE4E2` / `#B42318` | Retake (white outline) |
| 5 | Rohan → app: Rohan Khanna (roll 8) | `Roll 5 · 8A` → app: `Roll 8 · VIII-A` | Pending — `#FDEFD3` / `#92400E` | Capture (black) |

   Sub-lines use the **app's roll numbers and class style** (Figma's
   "Roll 1 · 8A" for Aarav is wrong for the app roster, where Aarav is
   roll 4 in VIII-A — see §2 point 3).
   - "Capture" button: background `#111111`, radius 999, padding 14
     horizontal / 8 vertical, label "Capture", 12 Semi Bold white.
   - "Retake" button: background white, 1px `#D8D8D1` border, radius 999,
     same padding, label "Retake", 12 Semi Bold `#1C1B22`.
   - Pill colours: Uploaded = success, Pending = warning, Uploading =
     info (`#EEF0FE` / `#2F3594`), Failed = error. App mapping per §1.1.

### 4.3 Behaviour (mock — no real camera)

- **State machine (from the Figma pills):** Pending → (Capture) →
  Uploading → Uploaded. Uploaded → (Retake) → Uploading → Uploaded.
  Failed → (Retake) → Uploading → Uploaded. No button is shown while a
  row is Uploading.
- **What Capture/Retake does in this app:** there is no camera and no
  backend. On tap, the row switches to "Uploading" and then to
  "Uploaded" after a short mock delay (builder's choice, ~1–2 s, same
  pattern as the existing screens' local state updates). A snackbar
  "Photo uploaded for {name}." matches Simpedu_AppW's copy. The Failed
  state is part of the initial mock data (Ananya's row starts Failed);
  the mock never produces a new failure on its own — **not specified in
  design** how a fresh failure would occur.
- **Class picker card:** Figma defines no behaviour. Follow the existing
  app pattern: make it open the same class picker as
  `TeacherAttendanceScreen` (all 8 classes from `TeacherData.allClasses`).
  Simpedu_AppW instead uses a dropdown in place of the card; the Figma
  card + picker-sheet approach is preferred here because it preserves the
  designed card. Flag the choice in the build report.
- **Counter line (Simpedu_AppW only, not in Figma):** AppW shows
  "{n} of {m} uploaded" under the class picker. Not in the Figma frame.
  Builder may add it (recommended — it makes the list's progress
  legible) and must flag it as an AppW addition if added.
- **Real camera (reference only, not to build now):** Simpedu_AppW
  (`teacher_photo_capture_screen.dart`) uses `image_picker`
  (`ImageSource.camera`, quality 80, maxWidth 1024) and uploads via
  `POST /api/students/upload-photo` (multipart field `photo`, form field
  `studentId`). If a real camera is ever wired into this app, that file is
  the reference implementation. Do not add the `image_picker` dependency
  for the mock build.

### 4.4 Images / icons

None. Initials avatars only. No new asset needed. (The parent side has
school photo albums in More Services, but nothing on this frame uses
them.)

---

## 5. T-10 — Profile

Frame name: `T-10 · Teacher — Profile`. Size 390 × 844.
No bottom nav. **No header at all in Figma** — the screen starts directly
with the gradient hero (no `head()` call). In the Flutter app the pushed
screen still gets the app's standard AppBar; the builder should hide the
AppBar title text for this screen so the hero is the first thing seen
(the existing `ProfileScreen` parent side is the pattern to check — it
renders its own header area).
Entry point (prototype.js): T-11 menu "Profile" only. There is no T-01
quick action for Profile.

### 5.1 Sections top-to-bottom

1. **Profile hero**: gradient `#3B82F6 → #8B5CF6` (Figma `GRAD_OBJ`,
   linear, top-left to bottom-right), radius 24, padding 20 horizontal /
   24 vertical, gap 12, all content centre-aligned:
   - Avatar: 72 × 72 circle, fill white at 25% opacity, initials "PN"
     (app persona Ms. Sharma → initials "MS"), 24 Extra Bold white,
     centred. **Figma uses an initials circle, not a photo** — do not
     substitute `teacher_portrait.jpg` here unless the user asks; the
     asset exists but the design specifies initials.
   - Name: Figma "Ms. Priya Nair" → app: **"Ms. Sharma"** (§2 point 1),
     24 Bold white.
   - Line 2: Figma "Class Teacher · 8A" → app: "Class Teacher · VIII-A",
     14 Regular white.
   - Line 3: "Greenwood High", 12 Regular white.
2. **Details card** (`cardT`, §1.2): five rows, each a vertical stack
   (gap 2): label 12 Semi Bold `#6E6E66`, value 16 Regular `#1C1B22`.
   Rows in Figma order:
   - Name — Figma "Ms. Priya Nair" → app: "Ms. Sharma"
   - Phone — "+91 98765 43210" (verbatim; demo number, also the parent's
     number in P-18)
   - Email — Figma "priya.nair@greenwood.edu" → **not specified in design
     for the Ms. Sharma persona; omit the row** (§2 point 1)
   - Subjects — Figma "Mathematics, Science" (keep with the flag in §2
     point 1)
   - Classes — Figma "8A, 8B" → app: "VIII-A, VIII-B, VII-A, VII-B"
     (from `TeacherData.myClasses`)
3. **Spacer** (flexible empty space pushing Sign out to the bottom).
4. **Sign out button**: full-width, background error solid `#D92D20`
   (keep this hex — no app token matches it, §1.1), radius 999, padding
   20 horizontal / 16 vertical, label "Sign out", 16 Semi Bold white,
   centred.

### 5.2 Behaviour

- **Sign out — Figma links it to P-01 Login** (cross-lane prototype:
  "T-10 sign out" → `P-01 · Parent — Login`). **This app has no login
  screen**: it opens on the role selector ("Choose your view"). The
  builder maps Sign out to **returning to the role selector**
  (`RoleSelectScreen`, pop until first route — the same navigation the
  teacher More screen's "Switch to Parent view" row already uses). Flag
  this mapping in the build report.
- **Confirmation dialog — not in Figma.** Simpedu_AppW shows one before
  signing out: title "Sign out?", body "You will need your phone number
  and password to sign in again.", actions Cancel / Sign out (red).
  Builder adds this dialog (AppW behaviour) — in this app the body copy
  still fits, since the role selector is the re-entry point. If the
  builder prefers strict Figma (no dialog), say so in the report; the
  dialog is the recommended choice.
- **No editing.** The details card is read-only in Figma; no edit
  affordance is specified. Builder does not add one.

### 5.3 Images / icons

None beyond the initials avatar. No new asset needed. Note:
`assets/images/teacher_portrait.jpg` (watercolor teacher portrait, used
on the teacher home hero) exists but Figma specifies initials for this
screen — see §5.1 point 1.

---

## 6. Navigation map (from prototype.js + cross-lane pass)

All links are ON_CLICK → destination frame, SMART_ANIMATE 0.3 s in
Figma. In the Flutter app these become `onPush` / `onSelectTab` calls in
the existing 5-tab teacher shell (Home, Classes, Academics,
Communication, More).

### 6.1 Into the three new screens

| From | Element | To |
|---|---|---|
| T-01 Teacher Home | Quick action "Fee collection" ("8 pending") | T-07 Fee collection |
| T-01 Teacher Home | Quick action "Capture photo" ("Class 8A" → app: "Class VIII-A") | T-08 Capture photos |
| T-11 More menu | Menu row "Fee collection" | T-07 Fee collection |
| T-11 More menu | Menu row "Capture photos" | T-08 Capture photos |
| T-11 More menu | Menu row "Profile" | T-10 Profile |

**Reachability work the builder must do (Figma assumes these exist, the
app does not have them yet):**

- The Flutter `TeacherHomeScreen` currently has 8 quick actions in a
  4-column grid (Timetable, Attendance, Homework, Announcements,
  Messages, Marks, Lesson Plans, Study Material). **It has no Fee
  collection and no Capture photo action.** Builder adds both actions
  (Figma labels/sub-labels: "Fee collection" / "8 pending";
  "Capture photo" / "Class 8A" → app: "Class VIII-A"). Grid is 4 columns
  × 2 rows today; adding two makes 10 — builder extends the grid to a
  third row or reflows per the existing `_QuickAction` pattern and flags
  the layout choice.
- The Flutter `TeacherMoreScreen` currently lists Lesson Plans, Study
  Material, Leave & Requests, Calendar, Reports, Settings, "Switch to
  Parent view". **It has none of Figma T-11's five rows.** Builder adds
  "Fee collection", "Capture photos", and "Profile" rows to
  `TeacherMoreScreen` (Figma T-11 order is Marks entry, Fee collection,
  Capture photos, Messages, Profile — but Marks entry and Messages
  already exist elsewhere in the app, so only the three missing rows are
  added; keep the existing rows). This is the primary entry point for
  T-10, which has no home quick action.

### 6.2 Out of the three new screens

| From | Element | To |
|---|---|---|
| T-07 Fee collection | (none in Figma) | Back via app AppBar → previous screen |
| T-08 Capture photos | (none in Figma) | Back via app AppBar → previous screen |
| T-10 Profile | "Sign out" button | Figma: P-01 Login. **App mapping: role selector** (§5.2) |

### 6.3 Bottom-nav behaviour (Figma teacher nav)

Figma's teacher bottom nav has 4 tabs — Home → T-01, Attendance → T-02,
Homework → T-03, More → T-11 — and it exists only on T-01, T-02, T-03,
T-09, T-11. The Flutter app's teacher shell has **5 tabs** (Home,
Classes, Academics, Communication, More) and is a different information
architecture; the new screens are pushed screens and do not alter the
shell. Do not add a 4-tab Figma nav to these screens.

---

## 7. Existing teacher screens → Figma frames (mapping)

One line each: whether the Flutter version matches the Figma frame, and
how it differs. Screen names are the Flutter classes in `lib/main.dart`.

- **T-01 Home** — `TeacherHomeScreen`. DIFFERS. Figma: gradient hero
  "Good morning, Ms. Nair" + pill "3 classes to mark" + "Tuesday · 3
  classes today"; 3 stat tiles (5 Homework to check / 12 Marks to enter /
  8 Fees due); 6 quick actions in a 2-column grid (Attendance "Mark
  today", Homework "4 assigned", Marks "2 open", Fee collection
  "8 pending", Capture photo "Class 8A", Chat "2 unread"); 4-tab bottom
  nav. Flutter: glass hero redesign (other agent, remote `118a294`) with
  Ms. Sharma, stats (42 students, 3 classes, 7 pending tasks,
  2 messages), 8 quick actions in a 4-column grid (Timetable,
  Attendance, Homework, Announcements, Messages, Marks, Lesson Plans,
  Study Material — **no Fee collection, no Capture photo**), "Today's
  Classes" list, 5-tab shell. The two missing quick actions are exactly
  the two missing screens in this spec.
- **T-02 Attendance marking** — `TeacherAttendanceScreen` (+
  `TeacherMarkAttendanceScreen`, `TeacherAttendanceHistoryScreen`).
  MATCHES in structure, DIFFERS in scale/extras. Figma: Class/Date
  pickers ("Class 8A", "Today"), "Students · 5", 5 rows with
  Present/Absent toggles, black "Submit attendance" button. Flutter:
  same pickers + summary, full 42-student roster with Present/Absent/
  **Leave** toggles + Save, and a 10-day history. Flutter adds the Leave
  option and history; Figma has only Present/Absent.
- **T-03 Homework** — `TeacherHomeworkScreen`. DIFFERS in data. Figma:
  4 rows — "Fractions worksheet" (8A · Mathematics, Due Fri, 28 Nov,
  Active), "Science: Plant life" (8A · Science, Due Tue, 25 Nov,
  Overdue), "English essay — My School" (8B · English, Due Sun, 30 Nov,
  Active), "Hindi: Noun exercise" (8A · Hindi, Due Thu, 20 Nov, Done) —
  plus a black "+" FAB → T-04. Flutter: "Chapter 5", "Practice Set –
  Algebra", "Revision Worksheet", "Worksheet – Fractions" (+ Completed
  tab + Assign Homework form). Only the Fractions worksheet overlaps.
- **T-04 Assign homework** — Assign Homework form inside
  `TeacherHomeworkScreen`. MATCHES in structure. Figma: back header;
  Details card (Class 8A, Subject Mathematics, Title "Fractions
  worksheet", Description "Complete exercises 1–10 on fractions.",
  96-height field); Schedule card (Due date "Fri, 28 Nov 2026";
  Attachments row + "+ Add file" pill); black "Assign" button → T-03.
  Flutter: the form exists and adds the item. One detail to verify while
  building: whether the Flutter form has the Attachments row — it was not
  confirmed in the sources read for this spec.
- **T-05 / T-06 Marks entry** — `TeacherMarksScreen` (+
  `TeacherEnterMarksScreen`, `TeacherReportScreen`). DIFFERS in
  structure. Figma T-05 is an exam-picker list: "Unit Test 2 —
  Mathematics" (8A · 20 students, Open), "Mid-Term — Science" (8A · 20
  students, Open), "Unit Test 1 — English" (8B · 18 students, Locked),
  "Quiz — Hindi" (8A · 20 students, Locked); tapping an Open row opens
  T-06, a per-student form ("Unit Test 2", "Mathematics · Class 8A ·
  Max 20 marks", marks 18/20, 15/20, 20/20, 17/20, –/20) with a black
  "Submit marks" button → T-05. Flutter has no exam-picker list and no
  Locked state: it shows a "Unit Test 1" summary (Maths 82, Science 78,
  English 88, Social Science 76, Computer 92), an Enter Marks roster
  with steppers + live average, and a class report. Different
  information architecture, same destination behaviour (enter → submit).
- **T-09 Messages** — `TeacherMessagesScreen` (+
  `TeacherComposeMessageScreen`, `ChatThreadScreen` reuse). DIFFERS in
  data. Figma: 4 chats — "Mrs. Sharma" (Aarav's mother · 10:24 AM,
  "Thank you for the update!", unread 2), "Mr. Verma" (Kabir's father ·
  9:02 AM, "When is the unit test?", unread 1), "Staff — Office"
  (Yesterday, "Staff meeting at 3 PM today."), "Mrs. Iyer" (Diya's mother
  · Yesterday, "Diya will be absent tomorrow."). Flutter: "Class VIII-A",
  "Riya Mehta", "Parent – Aarav S.", "Teaching Staff" (with compose
  adding a new thread on top). Same card pattern, different thread set.
- **T-11 More menu** — `TeacherMoreScreen`. DIFFERS substantially.
  Figma: one card, 5 rows — Marks entry, Fee collection, Capture photos,
  Messages, Profile — each with a 40px pastel dot and a "›", plus the
  4-tab bottom nav. Flutter: Lesson Plans, Study Material, Leave &
  Requests, Calendar, Reports, Settings, "Switch to Parent view" — none
  of Figma's five rows. See §6.1 for the rows the builder must add.
- **Teacher Profile — NO Flutter equivalent exists.** The only
  `ProfileScreen` in the app is the parent's (Rajesh Sharma / Aarav
  Sharma / Diya Sharma, with Contact / Children / Student details /
  School cards and a red Sign out button). T-10 is a new screen, not a
  variant of it. Do not reuse the parent ProfileScreen for the teacher.

---

## 8. Where Simpedu_AppW disagrees with Figma (and what governs)

Simpedu_AppW is the reference only where Figma is silent. Where the two
disagree, **Figma governs the School_App_UI build** except for the items
marked "AppW governs" below (behaviour Figma does not define at all).

### T-07 Fee collection

| Point | Figma | Simpedu_AppW | Governs |
|---|---|---|---|
| Class selection | Hardcoded subtitle "Class 8A · November", no picker | Class dropdown above the summary tiles | Figma layout; builder adds the app's class picker (§3.2) |
| Totals | Hardcoded "₹1,20,000" collected / "₹45,000" pending | Computed live from per-student fee status (demo fee-status: totalPaid 28000, remaining 20000, totalMandatory 48000 per student) | Figma numbers (§2 point 4) |
| Paid row sub-line | "Class 8A · ₹2,500" | "Class {label} · {totalMandatory}" (e.g. ₹48,000 in demo) | Figma |
| "No record" | Pill on Rohan's row, no Record button | Shown when no fee status exists for the student | Agree |
| Record button | No defined behaviour | Opens Record payment form (Amount, method Cash/UPI/Bank transfer/Cheque/Card/Online, Remarks, "Record payment" CTA, "Payment recorded." snackbar) | AppW governs (Figma silent) |
| Data source | Static mock rows | `GET /api/simple-fees/fee-status/:studentId/:academicYear`, `POST /api/simple-fees/:studentId/:academicYear/payment` | Neither — this app is mock-data only; builder uses `TeacherData` |

### T-08 Capture photos

| Point | Figma | Simpedu_AppW | Governs |
|---|---|---|---|
| Class selection | Static picker card with chevron, no behaviour | Class dropdown | Figma card; picker-sheet behaviour per §4.3 |
| Progress counter | None | "{n} of {m} uploaded" line under the picker | AppW (optional addition, flag if added) |
| Capture/Retake | Buttons only; no camera UI anywhere on the frame | Real camera via `image_picker` (`ImageSource.camera`, quality 80, maxWidth 1024) + `POST /api/students/upload-photo` (multipart `photo`, field `studentId`) | Figma for the list; mock behaviour per §4.3 (no camera dependency) |
| Button rules | No button while Uploading; Capture = black primary, Retake = white outline | Identical (code comment cites "Figma T-08") | Agree |
| Failure display | "Failed" pill on Ananya's row | Failure message shown as the row's sub-line in error colour | Figma pill; AppW's message line is a reasonable addition, flag if added |

### T-10 Profile

| Point | Figma | Simpedu_AppW | Governs |
|---|---|---|---|
| Details rows | Fixed 5: Name, Phone, Email, Subjects, Classes | Only non-empty rows, from API + session fallback: Teacher ID, Designation, Phone, Email, School, Subjects (no Name row in the card, no Classes row) | Figma rows, adapted per §2 point 1 |
| Hero line 2 | "Class Teacher · 8A" | Designation from profile/session (e.g. "Class Teacher") | Figma |
| Sign out | Direct link to P-01 Login | Confirmation dialog first ("Sign out?" / "You will need your phone number and password to sign in again." / Cancel / Sign out), then sign-out | AppW dialog + app mapping to role selector (§5.2) |
| Demo data | — | Demo backend has **no** teacher-profile mock (unmapped requests return a generic success stub), so no AppW demo values exist for this screen | Figma values govern |

### Shell / nav (applies to all three)

Simpedu_AppW's teacher shell uses a floating 4-tab nav (Home /
Attendance / Homework / More) — the same tabs as Figma's `bottomNavT`.
The School_App_UI app's teacher shell is a **5-tab** bar (Home, Classes,
Academics, Communication, More). The new screens are pushed screens in
the School_App_UI app and do not change its shell; do not import AppW's
4-tab nav.

---

## 9. Builder checklist

1. Add the three screens as new classes in `lib/main.dart` (house style:
   single file), wired through the existing `onPush` mechanism.
2. Extend `TeacherData` with per-student fee status and photo status maps
   for the full 42-student roster (Figma's 5 rows are the seed values, in
   Figma order — §2 point 3). Keep the Figma totals on T-07 (§2 point 4).
3. Add "Fee collection" and "Capture photo" quick actions to
   `TeacherHomeScreen` (§6.1); add "Fee collection", "Capture photos",
   "Profile" rows to `TeacherMoreScreen` (§6.1).
4. Implement the Record payment form (§3.2) and the mock Capture/Retake
   state machine (§4.3). No new packages (`image_picker` is NOT added).
5. T-10: hero with initials avatar (not the portrait photo), details card
   per §5.1 (Email row omitted — §2 point 1), Sign out → role selector
   with the AppW confirmation dialog (§5.2).
6. Use the app token column in §1.1 (not the Figma indigo palette), except
   the T-10 gradient hero and the `#D92D20` Sign out button, which keep
   their Figma values.
7. Add widget tests in `test/teacher_test.dart` following the existing
   tests (open each screen, tap Record/Capture/Retake/Sign out, assert the
   state change). Regenerate goldens only if the builder touches an
   existing golden screen — these three screens have no goldens in Figma
   scope; adding new goldens is the builder's call.
8. Report back: the §2 persona/email/subjects decisions as built, the
   §3.2 class-picker addition, the §4.3 counter-line choice, and any place
   where the builder deviated from this spec.

## Open decisions (not decided by this spec — needs the user)

- Whether Ms. Sharma teaches Mathematics + Science (T-10 Subjects row,
  §2 point 1) and what her email is (T-10 Email row omitted until
  supplied).
- Whether the Figma totals on T-07 (₹1,20,000 / ₹45,000) should one day be
  replaced by computed totals once real per-student fee data exists.
- Whether a real camera should ever be wired into T-08 (reference
  implementation exists in Simpedu_AppW; not part of this build).
