# Parent screens build spec — P-00, P-01, P-02, P-04, P-05, P-07, P-09, P-10, P-12, P-13, P-14, P-15

Build spec for the twelve parent screens missing from the School_App_UI
Flutter app. The builder implements these in
`~/workspace/App_UIs/apps/School_App_UI/lib/main.dart`, following the
existing parent screens. This file is the spec only — it changes no code.

## Sources (in authority order)

1. Figma parent scripts — `~/workspace/figma-parent-a/part1-splash-login-changepw.js`,
   `part2-home-homework.js`, `part3-details-fees.js`, `part4-prototype.js`;
   `~/workspace/figma-pb/b1.js`, `b2.js`, `b3.js`, `b4.js`, `helpers.js`,
   `prototype.js`; `~/workspace/figma-simpedu-p16-p19.js` (identical content
   is merged into `~/workspace/App_UIs/figma-plugin/code.js`, 1,177 lines).
   Figma governs layout, copy, and mock data. Every string and number below
   is quoted from these scripts unless marked otherwise.
2. `~/workspace/App_UIs/apps/School_App_UI/DESIGN_TOKENS.md` — token hex
   values, quoted verbatim in §1.
3. `~/workspace/work/Simpedu_AppW` (`lib/features/auth/`,
   `lib/features/parent/screens/`, `lib/features/parent/data/`,
   `lib/core/network/demo_backend.dart`) — the earlier Flutter app that
   already implements these twelve screens against a demo backend. Used
   ONLY where the Figma scripts are silent (behaviour of a button, what a
   form contains, empty/loading states). Disagreements are listed in §10.
4. The existing School_App_UI Flutter app (`lib/main.dart`, 7,144 lines,
   read-only for this spec) — governs house style: single-file screens,
   `AppColors`, the 5-tab parent shell (`HomeShell`), pushed screens with
   an `AppBar` back button, `SimpleDetailScreen` as the generic detail
   page these screens replace.

## Conventions used in this spec

- All frames are **390 × 844**, page background, content margin 20 on both
  sides (content width 350), vertical gap 16 between sections unless a
  y-coordinate is given.
- Type is Inter. Sizes/weights are given exactly as the scripts state them
  (e.g. "24 Bold" = 24pt Bold).
- "Not specified in design" means no Figma script states it — the builder
  follows the Simpedu_AppW behaviour noted, or the existing app pattern,
  and must not invent new copy.
- Figma class naming is "Class 8A"; the Flutter app writes "Class 8 •
  Section A" (Home, Profile) and "Class 8, Section A" (`_mockData`).
  **Builder uses the app's style ("Class 8 • Section A") everywhere.**
- Coordinates (x, y) are Figma canvas positions inside the 390 × 844
  frame; they are given so the builder can reproduce spacing, not so it
  must hardcode absolute positions in Flutter.

---

## 1. Shared foundations

### 1.1 Tokens — Figma values (from DESIGN_TOKENS.md) and app equivalents

The existing Flutter parent screens do NOT use the Figma indigo palette:
they use the app's cream/watercolor palette. The builder must use the
**app column** so the new screens match the screens already in the app;
the Figma column is quoted here because the spec was asked to quote it,
and so the mapping is explicit.

| Role | Figma token (hex) | App equivalent (lib/main.dart) |
|---|---|---|
| Page background | `page` `#F6F5F1` | `AppColors.paper` `#FBF6EC` |
| Card surface | `surface` `#FFFFFF` | `AppColors.card` `#FFFFFFFF` |
| Primary text | `ink` `#1C1B22` | `AppColors.ink` `#2B2620` |
| Secondary text | `sec` `#6E6E66` | `AppColors.muted` `#8A7F70` |
| Tertiary text | `ter` `#8F8F86` | `AppColors.muted` `#8A7F70` |
| Border / divider | `out` `#E8E6E0`, `outs` `#D8D8D1` | `AppColors.line` `#E5DCCB` |
| Black CTA | `black` `#111111` | `#111111` (same — house CTA colour) |
| Brand / links / selected chips | `ind600` `#434ED8`, `ind500` `#5B67E8` | `AppColors.sageDark` `#5F7F5B` (parent accent; the app's selected `FilterChips` and "Pay Now" button are sage) |
| Brand gradient (splash, logo tile, FAB, submit) | `g1 → g2` `#3B82F6 → #8B5CF6` | No app equivalent. **Kept verbatim for P-00 splash and the P-01 logo tile only** (brand moments). P-13 FAB and P-15 submit use the black house CTA instead — see §8. |
| Info pill bg / text | `indsoft` `#EEF0FE` / `onind` `#2F3594` | `AppColors.blueSoft` `#E3EBF7` / `AppColors.blue` `#5B7DB8` |
| Sky tint (avatars, stat tile) | `sky` `#E0E4FD` | `AppColors.blueSoft` `#E3EBF7` |
| Success bg / text | `oksoft` `#DDF3E4` / `onok` `#116B3B` | `AppColors.sageSoft` `#E7EFE3` / `AppColors.sageDark` `#5F7F5B` |
| Warning bg / text | `warnsoft` `#FDEFD3` / `onwarn` `#92400E` | `AppColors.amberSoft` `#FBF0D3` / `AppColors.amber` `#D99A2B` |
| Error bg / text | `errsoft` `#FDE4E2` / `onerr` `#B42318` | `AppColors.roseSoft` `#FBE3DC` / `AppColors.rose` `#D96C4F` |
| Pastel rose stat tint | `rose` `#FBE3E8` (fixed 2026-11-22; was `#FDE4E2`, colliding with `errsoft`) | `AppColors.roseSoft` `#FBE3DC` |
| Error solid (Sign out) | `err` `#D92D20` | `AppColors.rose` `#D96C4F` is the app's red; no screen in this spec has a sign-out button |
| Neutral pill bg / text | `#E8E6E0` / `#6E6E66` | `AppColors.line` `#E5DCCB` / `AppColors.muted` `#8A7F70` |

Type scale (DESIGN_TOKENS.md): Inter, 28 / 24 / 20 / 16 / 14 / 12, nav
labels 11 Semi Bold. Screen header: 24 Bold ink + 14 Regular secondary
below it. Detail header (with back): 20 Bold ink + 14 Regular secondary.

### 1.2 Shared Figma builders — geometry the builder reproduces

- `header(title, sub)`: title 24 Bold `#1C1B22` at (20, 56), subtitle 14
  Regular `#6E6E66` at (20, 92). Used by P-04, P-08, P-09, P-11, P-12, P-13.
- `headerBack` / `backBtn`: 40 × 40 white circle, 1px `#E8E6E0` border, at
  (20, 52); glyph "‹" 24 Semi Bold `#1C1B22` centred; title 20 Bold at
  (72, 56), subtitle 14 Regular `#6E6E66` at (72, 86). Used by P-05, P-07,
  P-10, P-14, P-15. **In the Flutter app the pushed screens use the
  standard `AppBar` back button instead** — the Figma back circle is not
  rebuilt; the title/subtitle sizes above still apply.
- `cardB` / `card`: white card, radius 24. Parent A cards (`hwRow`,
  `invRow`, attachment card) have a 1px `#E8E6E0` border; Parent B
  `cardB` has no border. In the app, use the existing `RowCard`/card
  pattern (white, radius 16, soft shadow) — see §1.3.
- `fieldA` (Parent A form field): label 12 Semi Bold `#8F8F86` above the
  box; box 350 × 56, white, radius 16, 1px `#E8E6E0` border; value 16
  Regular `#1C1B22` at (16, 18) inside the box.
- `blackBtnA`: 350 × 56, `#111111`, radius 999, label 16 Semi Bold white,
  centred. This is the house CTA shape in both Figma and the app.
- `pillA`: padding 12 horizontal / 6 vertical, radius 999, text 12 Semi
  Bold.
- `chipA`: padding 16 horizontal / 10 vertical, radius 999, text 14 Semi
  Bold. Selected chip: `#111111` bg + white text (P-04) or `#434ED8` bg +
  white text (P-13, P-15); unselected: white bg + `#1C1B22` text + 1px
  `#D8D8D1` border (P-04) or 1px `#E8E6E0` border (P-13, P-15).
- `navA` / `navB` / `bottomNavC` (floating bottom nav, tabs Home /
  Homework / Fees / More): 350 × 60 white pill (radius 999) at (20, 764),
  shadow black 12%, y 8, blur 24. Active tab: `#EEF0FE` pill (71.5 × 48)
  + `#434ED8` dot (20 × 20) + 11 Semi Bold `#2F3594` label. Inactive tab:
  `#D8D8D1` dot + 11 Semi Bold `#6E6E66` label. **Detail screens have NO
  bottom nav in Figma** (P-05, P-07, P-10, P-14, P-15). See §9 for how
  this nav relates to the app's 5-tab shell.
- Parent A/B screens draw **no status bar** (they rely on the device
  status bar). Parent C screens (`screenC`) draw "9:41" 15 Semi Bold
  `#1C1B22` at (20, 16) plus a battery glyph — the app does not need to
  draw this; the device status bar supplies it.
- Amounts use tabular figures where the app already does so (invoice
  amounts); the rupee sign is "₹" throughout.

### 1.3 House style in the existing app (what the builder follows)

- Single file `lib/main.dart`. `sidePadding = 20`. Screens are
  `StatelessWidget`/`StatefulWidget` classes taking an `onPush` callback
  (`PushPage`) and/or `onSelectTab`; pushed screens use `Navigator.push`
  with `MaterialPageRoute` and the standard `AppBar` (title 20-ish Bold).
- Shared helpers: `RowCard` (white card, radius 16, soft shadow, leading
  icon tile, title 16 Bold + subtitle 13 muted, chevron), `iconTile`
  (48 px, radius 14, tinted bg + coloured `Icons.*`), `FilterChips`
  (`ChoiceChip`, selected = `AppColors.sage`, white label), `heroImage`
  (watercolor illustration banner), `SimpleDetailScreen` (generic title +
  subtitle page — the new screens replace its uses for Homework, Fees
  rows, Results, Notifications, Help desk).
- The app uses Material `Icons.*` for all icons. Figma uses placeholder
  dots for nav icons and text glyphs ("‹", "›", "←", "+", "!", "★") for
  the rest — the builder maps these to the nearest `Icons.*` (e.g.
  `Icons.chevron_right`, `Icons.add`, `Icons.arrow_back`) following the
  existing screens, and does NOT add new image assets for them.
- Tests live in `test/`: `school_test.dart`, `teacher_test.dart`,
  `school_golden_test.dart` (390 × 844 goldens). New screens get widget
  tests in the same pattern; add goldens only if the builder follows the
  existing golden pattern.

### 1.4 Assets — none needed for these twelve screens

Figma uses no photographic images on any of the twelve frames. The "S"
logo mark is a text glyph ("S", Extra Bold) in a rounded tile — the app
already draws the same mark on Home (blue tile, "S" 24 Extra Bold white).
Avatars are initial circles, icons are dots/glyphs (see §1.3). The four
existing watercolor illustrations (`girl_backpack.webp`,
`girl_reading.webp`, `girl_portrait.webp`, `books_stack.webp`) are used by
the existing Home / Academics / Fees / More screens; Figma does not place
them on any of the twelve new screens, so the builder adds no image
assets and does not put illustrations on these screens.

---

## 2. Data decisions (read before building)

These are the points where the Figma design and the existing app disagree.
The decisions below are the spec; the builder does not re-decide them.

1. **Child persona — Figma (and Simpedu_AppW) say "Aarav Sharma, Class
   8A"; the app says "Riya Singh, Class 8 • Section A".** Figma headers
   ("Aarav Sharma · Class 8A"), notification copy ("Aarav's Half Yearly
   marks…", "PTM for Class 8A…") and the P-14 ticket description ("change
   of Aarav's bus route…") are all written for Aarav. Simpedu_AppW's demo
   backend agrees with Figma (Aarav Sharma, studentId S1001, Class 8-A,
   roll 12; sibling Diya Sharma, Class 5-B, roll 7). The School_App_UI
   app's parent side is Mrs. Singh's view of Riya Singh, Class 8 •
   Section A (Home greeting "Good Morning, Mrs. Singh", "Riya's School
   Dashboard", child card "Riya Singh / Class 8 • Section A"). **Builder
   keeps the app's persona (Riya Singh).** Mechanical substitutions,
   applied everywhere in this spec (the Figma original is quoted first,
   the built string second):
   - "Aarav Sharma · Class 8A" → "Riya Singh · Class 8 • Section A"
   - "Aarav Sharma · Class 8A · 2026–27" → "Riya Singh · Class 8 •
     Section A · 2026–27"
   - "Aarav's Half Yearly marks are now available under Results." →
     "Riya's Half Yearly marks are now available under Results."
   - "PTM for Class 8A is on Saturday, 24 Oct at 10:00 AM." → "PTM for
     Class 8 • Section A is on Saturday, 24 Oct at 10:00 AM."
   - "Requesting a change of Aarav's bus route from Route 4 to Route 7…"
     → "Requesting a change of Riya's bus route from Route 4 to Route 7…"
   - "Class 8A" on its own → "Class 8 • Section A".
   - Diya Sharma / "Diya · 5B" appears in Figma P-03 only (existing Home,
     §9) — no substitution is needed in the twelve new screens.
   - Parent name: Figma P-18 says the parent is Rajesh Sharma (father);
     Simpedu_AppW's demo parent is Rohit Sharma. The app's parent is
     "Mrs. Singh" and no other parent name exists in the app. **No parent
     name is printed on any of the twelve new screens**, so no substitution
     is needed; do not invent one.
   - School name: Figma says "Greenwood High" (P-00 footer, P-01). The
     app's parent side does not name the school (Home says "School ERP").
     Keep "Greenwood High" verbatim where Figma prints it. (Note: the
     app's teacher side says "Greenwood Public School" — a pre-existing
     inconsistency, out of scope for this spec.)
2. **Phone number "+91 98765 43210"** is demo data reused across roles (it
   is also the login field value and the P-18 parent phone). Keep verbatim.
3. **Dates are fixed mock dates (Oct–Nov 2026), not relative.** Keep them
   verbatim; do not convert to "today + N days" (Simpedu_AppW's demo
   backend uses relative dates — do not copy that behaviour here).
4. **Figma totals do not reconcile with the visible rows in two places;
   keep the Figma numbers as displayed and do not try to make them add
   up:**
   - P-09 trend line has 4 points (Unit Test 1 68, Mid-Term 74, Unit Test
     2 78, Half Yearly 82) but only 3 exam rows — Unit Test 1 has no row.
   - P-12 notification 3 says "₹4,500 received. Receipt REC-2026-1042 is
     in Fees." but the receipt itself is ₹8,500 (P-06/P-07). Keep both
     strings verbatim; the inconsistency is the design's, flagged here so
     the builder does not "fix" it silently.
5. **Bottom-nav active tab is "More" on P-08, P-09, P-12, P-13** even
   though those screens are not under More — that is what the Figma
   scripts state (`navB(f, 'More')`). Keep it in the spec; §9 explains
   how it maps to the app's shell.

---

## 3. P-00 · Splash, P-01 · Login, P-02 · Change password

### 3.1 P-00 · Splash

Frame name: `P-00 · Splash`. Size 390 × 844. No bottom nav, no header,
no status bar drawn. Flow starting point for the parent lane (prototype:
"Parent flow" starts here). No tap link is wired in the prototype
scripts — how/when the splash advances is "not specified in design" (see
AppW note below).

Layout, top to bottom (background is the full-bleed gradient
`#3B82F6 → #8B5CF6`, linear, left-to-right):

| Element | Geometry | Style |
|---|---|---|
| Deco circle 1 | (240, −80), 260 × 260 | White, 12% opacity |
| Deco circle 2 | (−90, 520), 240 × 240 | White, 10% opacity |
| Deco circle 3 | (300, 600), 140 × 140 | White, 8% opacity |
| Logo mark tile | (159, 220), 72 × 72, radius 24 | White fill; "S" 36 Extra Bold `#5B67E8`, centred |
| "Simpedu" | (20, 312), width 350, centred | 28 Extra Bold, white |
| "Attendance, homework and fees — in one place." | (20, 352), width 350, centred | 16 Regular, white, line height 24 |
| "Greenwood High  ·  Parent & Teacher app" | (20, 760), width 350, centred | 12 Regular, white (note: two spaces around "·") |

Navigation: none wired. The prototype's flow starting point is this
frame; the next frame in the flow is P-01 Login (implied, not a tap
link).

Simpedu_AppW cross-check (`lib/features/auth/splash_screen.dart`):
AppW's splash is a centred column on the same brand gradient — 96 × 96
`assets/icon/app_icon.png` in a rounded tile with a shadow (not the "S"
text tile), "Simpedu" display Bold white, tagline **"Your daily school
companion"** (different from Figma's "Attendance, homework and fees — in
one place."), a white 24px `CircularProgressIndicator` below, and no
footer line. The router moves on once `AuthProvider` finishes restoring
the session. **Disagreement:** tagline copy, logo treatment (real app
icon vs "S" text tile), spinner (AppW) vs static (Figma), footer line
(Figma only). The spec follows Figma; the builder keeps the "S" text
tile (no new asset — see §1.4) and shows the screen until the app
decides to advance (no duration is specified in either source).

### 3.2 P-01 · Parent — Login

Frame name: `P-01 · Parent — Login`. Size 390 × 844. Page background
`#F6F5F1` (app: `AppColors.paper`). No bottom nav.

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| Logo mark tile | (20, 24), 56 × 56, radius 18 | Gradient `#3B82F6 → #8B5CF6`; "S" 28 Extra Bold, white, centred |
| "Simpedu" | (92, 28), width 220 | 28 Extra Bold `#1C1B22` |
| "Greenwood High" | (92, 62), width 220 | 14 Regular `#6E6E66` |
| "Welcome back" | (20, 140), width 350 | 24 Bold `#1C1B22` |
| "Sign in to see your child's school day." | (20, 172), width 350 | 14 Regular `#6E6E66` |
| Role picker | (20, 216), 350 × 56, radius 999 | White fill, 1px `#E8E6E0` border |
| — "Parent" option (selected) | (6, 6) inside picker, 167 × 44, radius 999 | `#111111` fill; "Parent" 16 Semi Bold, white, centred |
| — "Teacher" option | (177, 6) inside picker, 167 × 44, radius 999 | Transparent fill; "Teacher" 16 Semi Bold `#1C1B22`, centred |
| Field "Phone number" | Label at (20, 296); box 350 × 56 at y + 24 | Label 12 Semi Bold `#8F8F86`; box white, radius 16, 1px `#E8E6E0` border; value "+91 98765 43210" 16 Regular `#1C1B22` at (16, 18) inside the box |
| Field "Password" | Label at (20, 392); box 350 × 56 at y + 24 | Same field style; value "••••••••" (8 bullets) |
| "Sign in" button | (20, 500), 350 × 56, radius 999 | `#111111`; label 16 Semi Bold, white, centred. Named "CTA — Sign in" in Figma |
| "Forgot password?" | (20, 576), width 350, centred | 14 Semi Bold `#434ED8` (app: `AppColors.sageDark`) |
| Demo hint card | (20, 640), 350 × 64, radius 16 | `#EEF0FE` fill (app: `AppColors.blueSoft`); "Demo mode — any phone number and password works." 12 Regular `#2F3594` (app: `AppColors.blue`), line height 18, at (16, 12) inside the card |

Behaviour: the role picker is a selection state only (no navigation is
wired to it). The fields show the prefilled demo values above — they are
display values in the design, not hints. "Sign in" accepts any phone /
password in demo mode (per the demo hint card).

Navigation: "Sign in" → **P-03 Home**. "Forgot password?" has **no
destination wired** in Figma — "not specified in design" for the tap
target (see AppW note below).

Simpedu_AppW cross-check (`lib/features/auth/login_screen.dart`):
AppW's login differs in layout and copy. Gradient hero card with a 64px
app icon + "Simpedu" + tagline **"Your school day, in one place."**;
"Welcome back" + **"Sign in with your phone number to continue."**;
role toggle is a `SegmentedButton` (Parent with `family_restroom` icon,
Teacher with `badge` icon, selected = accent-soft bg); fields are EMPTY
with hints "10-digit mobile number" and "Your account password", phone
is digits-only, max 10, validated ("Enter your phone number.",
"Phone numbers are 10 digits long.", "Enter your password."), password
has a show/hide toggle; "Sign in" is an `AppButton` with loading state
and a snackbar on failure; the footer is plain centred text **"Forgot
your password? Contact your school office to reset it."** (not a link);
there is **no demo hint card**. **Disagreements:** tagline, field
prefill vs empty + hints, role toggle style, validation + error strings
(AppW only), forgot-password behaviour (Figma link with no destination
vs AppW plain text), demo hint (Figma only). The spec follows Figma for
copy and layout. Where Figma is silent (validation, what happens on a
failed sign-in, the forgot-password destination), the builder follows
AppW: 10-digit phone validation with AppW's error strings, password
required, show/hide toggle, and the forgot-password line as AppW's plain
text — but keeps Figma's "Forgot password?" link styling (14 Semi Bold,
app accent) and, since no destination exists, leaves it as non-navigating
text unless the user supplies a reset flow. Do not invent a reset screen.

### 3.3 P-02 · Parent — Change password

Frame name: `P-02 · Parent — Change password`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). No bottom nav, no back
button in Figma.

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Set a new password" | (20, 64), width 350 | 24 Bold `#1C1B22` |
| "Your account was created with a default password. Choose a new one to continue." | (20, 100), width 350 | 14 Regular `#6E6E66`, line height 20 |
| Field "New password" | Label at (20, 180); box 350 × 56 at y + 24 | Same field style as P-01; value "••••••••••" (10 bullets) |
| Field "Confirm new password" | Label at (20, 276); box 350 × 56 at y + 24 | Same field style; value "••••••••••" (10 bullets) |
| "Update password" button | (20, 384), 350 × 56, radius 999 | `#111111`; label 16 Semi Bold, white, centred. Named "CTA — Update password" in Figma |
| "Use 8 or more characters with a mix of letters and numbers." | (20, 460), width 350, centred | 12 Regular `#8F8F86`, line height 18 |

Navigation: "Update password" → **P-03 Home** (cross-lane prototype
link). No back affordance in Figma; in the app this is a pushed screen,
so the standard `AppBar` back button applies.

Simpedu_AppW cross-check (`lib/features/auth/change_password_screen.dart`):
AppW's screen has the same title "Set a new password" and a lock-icon
row with **"Your account is still using its default password. Choose a
new one to continue."** (Figma: "Your account was created with a default
password.…"). Fields have hints ("At least 6 characters") and validation:
"Choose a new password.", **"Use at least 6 characters."**, "Repeat the
new password.", mismatch error "The new passwords do not match.", success
snackbar "Password updated. Welcome!". **Disagreements:** the subtitle
wording ("was created with" vs "is still using"), the length rule
(Figma: 8+ characters with a mix of letters and numbers; AppW: 6+
characters, no mix requirement), the hint line (Figma only). The spec
follows Figma for copy: hint "Use 8 or more characters with a mix of
letters and numbers." Where Figma is silent (validation behaviour), the
builder follows AppW's behaviour but with Figma's rule: minimum 8
characters with letters + numbers, mismatch error "The new passwords do
not match.", success "Password updated. Welcome!". Do not invent other
error strings.

---

## 4. P-04 · Homework, P-05 · Homework detail

### 4.1 P-04 · Parent — Homework

Frame name: `P-04 · Parent — Homework`. Size 390 × 844. Page background
`#F6F5F1` (app: `AppColors.paper`). Bottom nav, active tab **Homework**.

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Homework" | (20, 24), width 350 | 24 Bold `#1C1B22` |
| "Riya Singh · Class 8 • Section A" (Figma: "Aarav Sharma · Class 8A") | (20, 56), width 350 | 14 Regular `#6E6E66` |
| Filter chips row | y = 92, gap 8, starting x = 20 | `chipA` (padding 16 h / 10 v, radius 999, 14 Semi Bold). "All" selected: `#111111` bg, white text. "Due", "Overdue", "Done": white bg, `#1C1B22` text, 1px `#D8D8D1` border |
| Homework rows (4) | 350 × 92, white, radius 24, 1px `#E8E6E0` border, at y = 148 / 252 / 356 / 460 | See row table below |
| "Showing 4 of 4 · Pull to refresh" | (20, 580), width 350, centred | 12 Regular `#8F8F86` |

Homework row layout (same for all four): title 16 Semi Bold `#1C1B22`
at (16, 14), width 215; subject 14 Regular `#6E6E66` at (16, 38); due
line 12 Regular `#8F8F86` at (16, 62); status pill at top-right (16 px
from the right edge, y = 14), `pillA` style (12 Semi Bold).

| # | Title | Subject | Due line | Pill (bg / text) |
|---|---|---|---|---|
| 1 | Algebra: Linear equations | Mathematics | Due Fri, 21 Nov 2026 | Due — `#FDEFD3` / `#92400E` (app: amberSoft / amber) |
| 2 | Write a paragraph on Diwali | English | Due Sat, 22 Nov 2026 | Due — `#FDEFD3` / `#92400E` |
| 3 | Solar System model notes | Science | Due Mon, 17 Nov 2026 | Overdue — `#FDE4E2` / `#B42318` (app: roseSoft / rose) |
| 4 | Read Chapter 5 — The French Revolution | Social Science | Submitted Tue, 18 Nov 2026 | Done — `#DDF3E4` / `#116B3B` (app: sageSoft / sageDark) |

Navigation: every row → **P-05 Homework detail**. Bottom nav: Home →
P-03, Homework (self), Fees → P-06, More → P-19.

Simpedu_AppW cross-check (`parent_homework_screen.dart`,
`demo_backend.dart`): AppW has the same four filters (All / Due /
Overdue / Done) and the same row → detail navigation, plus loading
skeleton, error state ("You are offline" / "Something went wrong" +
retry), empty states ("No homework yet" / "Nothing here"), and
pull-to-refresh that reloads. Row subtitle format is "subject · Due
d MMM" (e.g. "Mathematics · Due 23 Nov"). **The demo data differs:**
AppW's demo homework is 3 items — "Fractions worksheet" (Mathematics,
due in 2 days, pending, "Solve questions 1–20 from chapter 4."),
"Plant cell diagram" (Science, due in 5 days, pending, "Draw and label
a plant cell."), "Essay: My favourite festival" (English, due yesterday,
completed, "300 words."). The spec keeps the Figma 4 rows verbatim.
Where Figma is silent (loading/error/empty states, refresh behaviour),
the builder follows AppW's states and copy above.

### 4.2 P-05 · Parent — Homework detail

Frame name: `P-05 · Parent — Homework detail`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). **No bottom nav.**
Back affordance in Figma is the 40 × 40 white circle at (20, 24) with
"←" 20 Semi Bold; in the app the standard `AppBar` back button applies.

This frame shows the detail for row 1 (Algebra). The other three rows
open the same layout with their own title / subject / due / pill — their
descriptions and attachments are "not specified in design" (see note at
the end of this section).

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Algebra: Linear equations" | (20, 84), width 350 | 24 Bold `#1C1B22`, line height 30 |
| Pills row | y = 140, gap 8, starting x = 20 | "Mathematics" — `#EEF0FE` / `#2F3594` (app: blueSoft / blue); "Due" — `#FDEFD3` / `#92400E` (app: amberSoft / amber). `pillA` style (12 Semi Bold) |
| "Due Friday, 21 November 2026 · Submit before 8:00 AM" | (20, 178), width 350 | 14 Regular `#6E6E66` |
| "Solve all problems from Exercise 4.2 (Q1–Q10) in your maths notebook. Show each step clearly and draw the graph for Q8. Bring your notebook to class on Friday for checking." | (20, 214), width 350 | 16 Regular `#1C1B22`, line height 24 |
| "Attachment" | (20, 356), width 350 | 20 Semi Bold `#1C1B22` |
| Attachment card | (20, 388), 350 × 72, radius 24 | White, 1px `#E8E6E0` border |
| — PDF icon | (16, 16) inside card, 40 × 40, radius 12 | `#FDE4E2` fill (app: roseSoft); "PDF" 10 Extra Bold `#B42318` (app: rose), centred |
| — "Linear-Equations-Worksheet.pdf" | (68, 14) inside card, width 266 | 14 Semi Bold `#1C1B22` |
| — "2 pages · 1.2 MB" | (68, 38) inside card, width 266 | 12 Regular `#8F8F86` |

Navigation: back → **P-04 Homework**. The attachment row has no tap
link wired in Figma.

Simpedu_AppW cross-check (`parent_homework_detail_screen.dart`): AppW's
detail has a hero card (assignment icon + title + subject + status
pill), a due row with a calendar icon ("Due Friday, 21 November 2026"
format), a "Details" heading, and the description — or the fallback
**"No additional details were provided by the teacher."** when empty.
**AppW has no attachment section at all — the Figma P-05 attachment
card is omitted there.** The spec follows Figma: the attachment section
is built. Where Figma is silent (empty description), the builder uses
AppW's fallback string.

**Not specified in design:** description text and attachment for rows 2–4
(Diwali paragraph, Solar System notes, French Revolution). The builder
reuses this layout with each row's title / subject / due / pill from
§4.1, and shows the attachment section only when an attachment exists
for that item (none is specified — default: no attachment section for
rows 2–4 until the user supplies the data). Do not invent descriptions
or file names for them.

---

## 5. P-07 · Invoice detail

Frame name: `P-07 · Parent — Invoice detail`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). **No bottom nav.**
Back affordance in Figma is the 40 × 40 white circle at (20, 24) with
"‹" 24 Semi Bold; in the app the standard `AppBar` back button applies.
(P-06 Fees itself is an existing screen — see §9. This frame is the
detail for invoice row 1, REC-2026-1042.)

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Receipt no. REC-2026-1042" | (20, 84), width 350 | 14 Regular `#6E6E66` |
| "₹8,500" | (20, 108), width 350 | 28 Extra Bold `#1C1B22` |
| "Paid on 5 November 2026" | (20, 146), width 350 | 14 Regular `#6E6E66` |
| "Paid" pill | (20, 176) | `#DDF3E4` / `#116B3B` (app: sageSoft / sageDark), `pillA` style |
| "Breakup" | (20, 224), width 350 | 20 Semi Bold `#1C1B22` |
| Line-items card | (20, 256), 350 × 196, radius 24 | White, 1px `#E8E6E0` border |
| — "Tuition fee (Oct–Nov)" / "₹8,000" | (16, 16) inside card | Label 16 Regular `#1C1B22`, width 200; amount 16 Semi Bold, right-aligned, width 100 |
| — "One-time fees" / "₹500" | (16, 52) inside card | Same row style |
| — "Late fee" / "₹0" | (16, 88) inside card | Same row style |
| — Divider | (16, 126) inside card, 318 × 1 | `#E8E6E0` |
| — "Total paid" / "₹8,500" | (16, 142) inside card | Label 16 Semi Bold, amount 16 Bold, right-aligned |
| "Payment details" | (20, 472), width 350 | 20 Semi Bold `#1C1B22` |
| Payment-facts card | (20, 504), 350 × 150, radius 24 | White, 1px `#E8E6E0` border |
| — "Method" / "UPI" | (16, 14) / (16, 30) inside card | Label 12 Regular `#8F8F86`; value 14 Semi Bold `#1C1B22` |
| — "Transaction ID" / "UPI/9283746510" | (16, 58) / (16, 74) inside card | Same fact style |
| — "Remarks" / "Paid in full for Oct–Nov 2026" | (16, 102) / (16, 118) inside card | Same fact style |

Navigation: back → **P-06 Fees**.

Simpedu_AppW cross-check (`parent_invoice_detail_screen.dart`,
`demo_backend.dart`): AppW's invoice detail has an AppBar titled
"Receipt REC-2026-1042" (Figma: "Receipt no. REC-2026-1042" as a 14pt
line), a hero card with a receipt icon + receipt number + amount in
green + "Paid 5 November 2026", then sections titled **"Line items"**
(Figma: "Breakup") and **"Payment"** (Figma: "Payment details"). Line
items are dynamic: one row per month (month name, tuition + transport),
an indented "Transport — {month}" row when transport > 0, one-time fee
names (amount shown only on the "One-time fees total" row), "Late fee"
**only when > 0** (Figma always shows it, even ₹0), divider, then
**"Total"** (Figma: "Total paid"). Payment facts are "Paid on" /
"Method" / "Transaction ID" (only when present) / "Remarks" (only when
present). **Disagreements:** section titles, "Total" vs "Total paid",
late-fee row conditional vs always, receipt title wording, amount colour
(AppW green vs Figma ink). The spec follows Figma. **The demo data
differs entirely:** AppW's demo invoices are RCP-2026-120 / -119 / -118,
₹4,000 each, months September / August / July, tuition ₹4,000, no
one-time fees — none of that is used here.

**Not specified in design:** the breakup values for the other two
invoices (REC-2026-0987, Aug–Sep 2026, paid 4 Sep 2026 · Cash, ₹8,500;
REC-2026-0911, Jun–Jul 2026, paid 2 Jul 2026 · Bank transfer, ₹8,500).
The builder reuses this layout with each invoice's receipt number /
months / paid line / amount from P-06 (§9, Fees row data) and shows the
breakup and payment facts only when the data exists for that invoice
(none is specified — default: show the same "Breakup" structure with the
invoice's own total, and the payment facts from its paid line, until the
user supplies per-invoice data). Do not invent breakup numbers for them.

For reference, the P-06 Fees invoice rows this screen is reached from
(existing screen, §9):

| Receipt | Months | Paid line | Amount |
|---|---|---|---|
| REC-2026-1042 | Oct–Nov 2026 | Paid 5 Nov 2026 · UPI | ₹8,500 |
| REC-2026-0987 | Aug–Sep 2026 | Paid 4 Sep 2026 · Cash | ₹8,500 |
| REC-2026-0911 | Jun–Jul 2026 | Paid 2 Jul 2026 · Bank transfer | ₹8,500 |

---

## 6. P-09 · Results, P-10 · Exam detail

### 6.1 P-09 · Parent — Results

Frame name: `P-09 · Parent — Results`. Size 390 × 844. Page background
`#F6F5F1` (app: `AppColors.paper`). Bottom nav, active tab **More**
(see §2.5 — the scripts state `navB(f09, 'More')`).

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Results" | (20, 56), width 350 | 24 Bold `#1C1B22` (header) |
| "Riya Singh · Class 8 • Section A" (Figma: "Aarav Sharma · Class 8A") | (20, 92), width 350 | 14 Regular `#6E6E66` (header sub) |
| Trend card | (20, 128), 350 × 196, radius 24 | White, no border (`cardB`) |
| — "Performance trend" | (36, 144), width 200 | 16 Semi Bold `#1C1B22` |
| — "82%" | (36, 172), width 100 | 28 Extra Bold `#1C1B22` |
| — "+14.0 pts" pill | (116, 178), 84 × 26 | `#DDF3E4` / `#116B3B` (app: sageSoft / sageDark), 12 Semi Bold |
| — "latest · Half Yearly" | (212, 182), width 138 | 12 Regular `#6E6E66` |
| — Polyline chart | Points (56, 266), (152, 247), (248, 235), (334, 222) | 3 px line `#434ED8` (app: `AppColors.blue`); dots 10 px `#434ED8` with 5 px white centre |
| — "Unit Test 1" | (36, 292), width 120 | 12 Regular `#6E6E66` |
| — "Half Yearly" | (254, 292), width 100, right-aligned | 12 Regular `#6E6E66` |
| Exam rows (3) | 350 × 76, white, radius 24, at y = 336 / 424 / 512 | See row table below |

Trend values (oldest → newest): Unit Test 1 **68**, Mid-Term **74**,
Unit Test 2 **78**, Half Yearly **82**. The trend is always shown in
Figma — see the AppW disagreement note below.

Exam row layout: score badge 52 × 52 `#EEF0FE` (app: blueSoft), radius
16, at (36, y + 12), with the score ("82%") 16 Bold `#2F3594` (app:
blue) centred in it; name 16 Semi Bold `#1C1B22` at (100, y + 12);
meta 14 Regular `#6E6E66` at (100, y + 36); sub 12 Regular `#8F8F86`
at (100, y + 56); chevron "›" 20 Semi Bold `#8F8F86` at (320, y + 26),
width 34, centred.

| # | Name | Meta | Sub | Score |
|---|---|---|---|---|
| 1 | Half Yearly Exam | Half Yearly · 20 Oct 2026 | 6 subjects | 82% |
| 2 | Unit Test 2 | Unit test · 22 Sep 2026 | 6 subjects | 78% |
| 3 | Mid-Term Exam | Mid-term · 18 Aug 2026 | 6 subjects | 74% |

Navigation: every exam row → **P-10 Exam detail**. Bottom nav: Home →
P-03, Homework → P-04, Fees → P-06, More → P-19.

Simpedu_AppW cross-check (`parent_marks_screen.dart`,
`demo_backend.dart`): AppW's Results screen is titled "Results", shows
the same trend card + exam rows, and row tap → exam detail. Differences:
- **Trend visibility (open question, unresolved):** AppW's `_TrendCard`
  returns an empty widget when there are fewer than 3 exams — the code
  comment says "Hidden when there is only one exam — a single point is
  not a trend", but the code hides below 3. Figma always shows the trend
  card. **The spec follows Figma (always show).** The builder does not
  re-decide this; the parent's call is still pending.
- **Delta format:** Figma "+14.0 pts"; AppW computes latest − first as a
  whole number ("+14 pts") with a success/error/neutral tone by sign.
- **Chart:** Figma is a 4-point polyline with dots and first/last exam
  names as axis labels; AppW is a sparkline (`CustomPaint`) with a
  gradient fill under the line and the same first/last labels.
- **Score badge tone:** Figma always `#EEF0FE` / `#2F3594`; AppW colours
  it by percentage (≥75 success, 40–74 warning, <40 error).
- **Demo data differs:** AppW's demo has 3 exams (Unit Test 2, Mid-Term,
  Unit Test 1), 4 subjects (Mathematics, Science, English, Hindi), out
  of 50 marks, averages 80 / 74 / 68. The spec keeps the Figma exams,
  subjects and percentages verbatim.
- AppW adds loading skeleton, error state and the empty state "No results
  yet / Exam results will appear here once teachers publish them." —
  Figma has none of these; the builder follows AppW for those states.

### 6.2 P-10 · Parent — Exam detail

Frame name: `P-10 · Parent — Exam detail`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). **No bottom nav.**
Back affordance in Figma is the 40 × 40 white circle at (20, 52) with
"‹" 24 Semi Bold ("Back — Exam detail"); in the app the standard
`AppBar` back button applies.

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Half Yearly Exam" | (72, 56), width 298 | 20 Bold `#1C1B22` |
| "20 Oct 2026 · Half Yearly" | (72, 86), width 298 | 14 Regular `#6E6E66` |
| Summary card | (20, 128), 350 × 112, radius 24 | White, no border (`cardB`) |
| — "Average score" | (36, 144), width 200 | 12 Regular `#6E6E66` |
| — "82%" | (36, 164), width 100 | 28 Extra Bold `#1C1B22` |
| — "+14.0 pts" pill | (124, 170), 84 × 26 | `#DDF3E4` / `#116B3B` (app: sageSoft / sageDark), 12 Semi Bold |
| — "493 of 600 marks · Grade A" | (36, 206), width 318 | 14 Regular `#6E6E66` |
| Subject rows (6) | 350 × 68, white, radius 24, at y = 256 + i × 78 | See row table below |

Subject row layout: name 15 Semi Bold `#1C1B22` at (36, y + 10), width
220; score "N / 100" 15 Bold `#2F3594` (app: blue), right-aligned, at
(254, y + 10), width 100; track 318 × 6 `#E8E6E0` (app: line), radius
999, at (36, y + 42); fill width `round(318 × score / 100)`, 6 px
`#434ED8` (app: blue), radius 999.

| Subject | Score |
|---|---|
| Mathematics | 88 / 100 |
| Science | 85 / 100 |
| Computer Science | 84 / 100 |
| Social Science | 81 / 100 |
| English | 79 / 100 |
| Hindi | 76 / 100 |

Check: 88 + 85 + 84 + 81 + 79 + 76 = 493 of 600 = 82.17%, shown as 82%
and Grade A. The summary line is a fixed string, not computed in the
design — keep it verbatim.

Navigation: back → **P-09 Results**.

Simpedu_AppW cross-check (`parent_exam_detail_screen.dart`): AppW's
exam detail has a hero card (grade icon + exam name + date +
"82% average · 6 subjects"), a "Subject-wise marks" section heading,
and per-subject rows with subject + **Grade pill** ("Grade A" etc.),
"88 / 100" + percentage, a progress bar coloured by tone (green ≥75,
amber 40–74, red <40), and optional "Class rank: N" and remarks lines.
**Disagreements:** Figma has no grade pill per subject, no rank, no
remarks, and no section heading; its summary line is "493 of 600 marks ·
Grade A" (AppW: "82% average · 6 subjects"); Figma bars are all indigo
(AppW: tone-coloured). The spec follows Figma. Where Figma is silent
(rank/remarks), the builder does not add them. AppW's demo data differs
(4 subjects, out of 50) and is not used.

---

## 7. P-12 · Notifications

Frame name: `P-12 · Parent — Notifications`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). Bottom nav, active tab
**More** (scripts state `navB(f12, 'More')`).

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Notifications" | (20, 56), width 350 | 24 Bold `#1C1B22` (header) |
| "School updates & alerts" | (20, 92), width 350 | 14 Regular `#6E6E66` (header sub) |
| Notification cards (5) | 350 × 92, white, radius 24, at y = 128 + i × 104 | See card table below |

Card layout: title 15 Semi Bold `#1C1B22` at (36, y + 12), width 240;
"when" 12 Regular `#8F8F86` at (276, y + 14), width 60, right-aligned;
unread dot 8 × 8 `#434ED8` (app: blue) at (344, y + 16) — only on unread
cards; message 13 Regular `#6E6E66`, line height 18, at (36, y + 38),
width 318.

| # | Title | Message | When | Unread |
|---|---|---|---|---|
| 1 | Half Yearly results published | Riya's Half Yearly marks are now available under Results. (Figma: "Aarav's Half Yearly marks…") | 2h ago | Yes |
| 2 | Parent–Teacher Meeting | PTM for Class 8 • Section A is on Saturday, 24 Oct at 10:00 AM. (Figma: "PTM for Class 8A…") | 5h ago | Yes |
| 3 | Fee payment received | ₹4,500 received. Receipt REC-2026-1042 is in Fees. | 1d ago | No |
| 4 | Diwali holidays | School will remain closed from 7–10 November for Diwali. | 2d ago | No |
| 5 | New homework assigned | Mathematics: Algebra worksheet is due on 24 October. | 3d ago | No |

Navigation: bottom nav only (Home → P-03, Homework → P-04, Fees →
P-06, More → P-19). **No row tap destination is wired in Figma** —
tapping a notification goes nowhere in the prototype.

Simpedu_AppW cross-check (`parent_notifications_screen.dart`,
`demo_backend.dart`): AppW's Notifications has an AppBar "Notifications"
with a **"Mark all read"** text action (shown only when unread > 0), a
header line "**N** unread" or "You are all caught up", rows with a 10 px
leading dot (accent when unread, transparent when read — the space is
preserved so titles stay aligned), tap marks the item read (optimistic
local update, best-effort server write), relative time computed from the
timestamp ("2h ago" style), and the empty state "All caught up / New
announcements and updates will appear here." **Disagreements:** unread
dot position (Figma top-right corner vs AppW leading), "Mark all read"
action (AppW only), unread-count header line (AppW only), tap-to-mark-
read behaviour (AppW only — Figma wires nothing), empty state (AppW
only). The spec follows Figma for layout and copy. Where Figma is silent
(mark-read behaviour, "Mark all read", empty state), the builder follows
AppW: tap marks read, "Mark all read" appears when unread > 0, empty
state copy as above. **The demo data differs:** AppW's demo has 3 items
("Homework assigned" / "Fractions worksheet due in 2 days.",
"Fee reminder" / "October tuition fee is due on the 10th.",
"Unit Test 2 results" / "Results are now available."). The spec keeps
the Figma 5 items verbatim (with the §2 persona substitutions).

**Design inconsistency, preserved:** notification 3 says "₹4,500
received" while receipt REC-2026-1042 is ₹8,500 (§2.4). Keep both
strings verbatim.

Note for the builder: the existing app has an `AnnouncementsScreen`
(four notices with filter chips, reached from the Home bell icon) and a
"Notifications" row on Profile that opens `SimpleDetailScreen`. P-12
Notifications is a separate screen from Announcements — do not merge
them. The existing Announcements content (Annual Sports Day, PTM,
etc. in `_mockData`) is different data from the P-12 list above.

---

## 8. P-13 · Help desk, P-14 · Ticket detail, P-15 · Create ticket

### 8.1 P-13 · Parent — Help desk

Frame name: `P-13 · Parent — Help desk`. Size 390 × 844. Page background
`#F6F5F1` (app: `AppColors.paper`). Bottom nav, active tab **More**.

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Help desk" | (20, 56), width 350 | 24 Bold `#1C1B22` (header) |
| "Raise & track tickets" | (20, 92), width 350 | 14 Regular `#6E6E66` (header sub) |
| Filter chips row | y = 128, height 36, radius 999, text 14 Semi Bold centred | "All" at x = 20, w = 56, selected: `#434ED8` bg (app: sage), white text. "Open" at x = 84, w = 72; "Resolved" at x = 164, w = 104 — unselected: white bg, `#1C1B22` text, 1px `#E8E6E0` border |
| Ticket rows (3) | 350 × 76, white, radius 24, at y = 180 + i × 88 | See row table below |
| New-ticket FAB | (314, 692), 56 × 56, radius 999 | Gradient `#3B82F6 → #8B5CF6` in Figma; "+" 28 Semi Bold, white, centred; shadow indigo 35%, y 8, blur 16. Named "CTA — New ticket". **In the app the builder uses the black house CTA** (`#111111`, same shape/size/glyph) — see note below |

Ticket row layout (card named "Ticket — {subject}"): subject 15 Semi
Bold `#1C1B22` at (36, y + 12), width 230; date 12 Regular `#6E6E66`
at (36, y + 38); status pill 78 × 26 at (272, y + 25), 12 Semi Bold.

| # | Subject | Date | Status (bg / text) |
|---|---|---|---|
| 1 | Bus route change request | 18 Oct 2026 | Open — `#FDEFD3` / `#92400E` (app: amberSoft / amber) |
| 2 | ID card reprint | 12 Oct 2026 | Open — `#FDEFD3` / `#92400E` |
| 3 | Fee receipt correction | 2 Oct 2026 | Resolved — `#DDF3E4` / `#116B3B` (app: sageSoft / sageDark) |

Navigation: every ticket row → **P-14 Ticket detail**. FAB → **P-15
Create ticket**. Bottom nav: Home → P-03, Homework → P-04, Fees → P-06,
More → P-19.

FAB note: Figma's FAB is a gradient circle. The app has no gradient
button token; its primary actions are black (`#111111`) — and
Simpedu_AppW's help-desk FAB is a black extended button labelled "New
ticket". The builder keeps Figma's 56 px circle with the "+" glyph but
renders it in the black house CTA colour. If the parent prefers the
Figma gradient here, it is a one-line change (the gradient is quoted
above).

Simpedu_AppW cross-check (`parent_tickets_screen.dart`,
`demo_backend.dart`): AppW's Help desk has the same three filters (All /
Open / Resolved), the same row → detail navigation, a floating action
button that opens the create screen and reloads the list on return
(`pop(true)` → reload), loading skeleton, error state, and empty states
("No tickets yet / Raise a ticket if you need help from the school
office." with a "Raise a ticket" action; "Nothing here" for a filtered
empty list). Row subtitle format is "ticketId · Category · date" (e.g.
"TKT-1042 · Administrative · 18 Oct 2026") with the status pill as the
trailing widget (open → info tone, resolved/closed → success, rejected →
error). **Disagreements:** FAB style (Figma gradient circle "+" vs AppW
black extended "New ticket"), row subtitle content (Figma date only vs
AppW ticketId · category · date), status pill tones. The spec follows
Figma for layout and copy. Where Figma is silent (loading/error/empty
states, reload-after-create), the builder follows AppW's states and copy
above. **The demo data differs:** AppW's demo has 2 tickets —
"TKT-1042 / Bus route change / Requesting a change to route 4 from next
month. / administrative / medium / in_progress / principal" and
"TKT-0998 / Receipt not received / August fee receipt was not emailed. /
financial / low / resolved / fee_manager". The spec keeps the Figma 3
rows verbatim.

### 8.2 P-14 · Parent — Ticket detail

Frame name: `P-14 · Parent — Ticket detail`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). **No bottom nav.**
Back affordance in Figma is the 40 × 40 white circle at (20, 52) with
"‹" 24 Semi Bold ("Back — Ticket detail"); in the app the standard
`AppBar` back button applies.

This frame shows the detail for ticket row 1 (Bus route change request).
The other two tickets open the same layout with their own subject / date
/ status — their category, priority, description and last-update lines
are "not specified in design" (see note at the end of this section).

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "Bus route change request" | (72, 56), width 298 | 20 Bold `#1C1B22` |
| "Ticket #TKT-1042 · Raised 18 Oct 2026" | (72, 86), width 298 | 14 Regular `#6E6E66` |
| Status + facts card | (20, 128), 350 × 116, radius 24 | White, no border (`cardB`) |
| — "Open" pill | (36, 144), 72 × 26 | `#FDEFD3` / `#92400E` (app: amberSoft / amber), 12 Semi Bold |
| — "Category" | (36, 184), width 150 | 12 Regular `#8F8F86` |
| — "Transport" | (36, 202), width 150 | 15 Semi Bold `#1C1B22` |
| — "Priority" | (200, 184), width 150 | 12 Regular `#8F8F86` |
| — "Medium" | (200, 202), width 150 | 15 Semi Bold `#1C1B22` |
| Description card | (20, 260), 350 × 200, radius 24 | White, no border (`cardB`) |
| — "Description" | (36, 276), width 318 | 14 Semi Bold `#1C1B22` |
| — "We have moved to a new house in Sector 12. Requesting a change of Riya's bus route from Route 4 to Route 7 for the morning pickup, starting 1 November. The new pickup point is near the Sector 12 park gate." (Figma: "…change of Aarav's bus route…") | (36, 300), width 318 | 14 Regular `#6E6E66`, line height 20 |
| — "Last update · 20 Oct 2026 — School office" | (36, 424), width 318 | 12 Regular `#8F8F86` |

Navigation: back → **P-13 Help desk**.

Simpedu_AppW cross-check (`parent_ticket_detail_screen.dart`): AppW's
ticket detail has an AppBar titled with the ticket ID ("TKT-1042"), a
hero card (support icon + subject + status pill + "ticketId · Category"
caption), the description as plain body text (no "Description" heading,
no card), and a "Details" card with facts: **To** (authority, e.g.
"Principal"), Category, Priority, Raised (full datetime), Updated (full
datetime). **Disagreements:** Figma puts Category + Priority in the
status card (2-column) and shows a "Last update · 20 Oct 2026 — School
office" line; AppW puts Category + Priority in a "Details" card, adds a
"To" (authority) fact and Raised/Updated datetimes, and has no
last-update line. The spec follows Figma. Where Figma is silent (the
"To" authority), the builder does not add it — AppW's demo ticket has
authorityType "principal", but Figma's ticket has no authority field, so
there is nothing to show.

**Not specified in design:** category, priority, description and
last-update for tickets 2–3 ("ID card reprint", "Fee receipt
correction"). The builder reuses this layout with each ticket's subject /
date / status from §8.1 and shows the facts/description sections only
when the data exists for that ticket (none is specified — default: the
status pill + title/subtitle only, until the user supplies the data). Do
not invent categories, priorities or descriptions for them.

### 8.3 P-15 · Parent — Create ticket

Frame name: `P-15 · Parent — Create ticket`. Size 390 × 844. Page
background `#F6F5F1` (app: `AppColors.paper`). **No bottom nav.**
Back affordance in Figma is the 40 × 40 white circle at (20, 52) with
"‹" 24 Semi Bold ("Back — Create ticket"); in the app the standard
`AppBar` back button applies.

Layout, top to bottom:

| Element | Geometry | Style / copy |
|---|---|---|
| "New ticket" | (72, 56), width 298 | 20 Bold `#1C1B22` |
| "Tell us what's wrong" | (72, 86), width 298 | 14 Regular `#6E6E66` |
| "Category" | (20, 128), width 350 | 14 Semi Bold `#1C1B22` |
| Category chips | y = 156, height 36, radius 999, text 14 Semi Bold centred | "Transport" x = 20, w = 92, selected: `#434ED8` bg (app: sage), white text. "Fees" x = 120, w = 56; "Academics" x = 184, w = 100; "Other" x = 292, w = 64 — unselected: white bg, `#1C1B22` text, 1px `#E8E6E0` border |
| "Priority" | (20, 212), width 350 | 14 Semi Bold `#1C1B22` |
| Priority chips | y = 240, height 36, radius 999, text 14 Semi Bold centred | "Low" x = 20, w = 60; "Medium" x = 88, w = 84, selected: `#434ED8` bg (app: sage), white text; "High" x = 180, w = 64 — unselected as above |
| "Description" | (20, 296), width 350 | 14 Semi Bold `#1C1B22` |
| Description field | (20, 324), 350 × 140, radius 16 | White, 1px `#E8E6E0` border; placeholder "Describe the issue in a few lines…\n\nInclude dates, names or receipt numbers if relevant." 14 Regular `#8F8F86`, line height 20, at (36, 340), width 318 |
| "Submit ticket" button | (20, 500), 350 × 56, radius 16 | Gradient `#3B82F6 → #8B5CF6` in Figma; label 16 Semi Bold, white, centred. Named "CTA — Submit ticket". **In the app the builder uses the black house CTA** (`#111111`, same size/radius/label) — see note below |

Navigation: back → **P-13 Help desk**. "Submit ticket" → **P-13 Help
desk** (list).

Submit-button note: Figma's submit is a gradient button with radius 16
(note: radius 16, not the 999 of `blackBtnA`). The app has no gradient
button token; its primary actions are black. The builder keeps Figma's
size, radius and label and renders it in the black house CTA colour. If
the parent prefers the Figma gradient here, it is a one-line change (the
gradient is quoted above).

Simpedu_AppW cross-check (`parent_create_ticket_screen.dart`,
`parent_tickets_repository.dart`): AppW's create-ticket form differs
structurally. It has a **Subject** field (required; hint "What is this
about?"; error "Enter a subject"), a **"To"** dropdown (authorities:
principal, hr_recruiter, fee_manager, librarian, super_admin — labels
are the values with underscores replaced and first letter capitalised),
a **Category** dropdown (categories: academic, administrative, technical,
financial, library, other), a **Priority** chip row with **four**
options (low, medium, high, **urgent**), a **Description** field (min 3 /
max 5 lines, hint "Describe the issue in detail", error "Describe the
issue"), and a button labelled **"Raise ticket"** (not "Submit ticket");
on success it shows the snackbar "Ticket raised successfully." and pops
with `true` so the list reloads. **Disagreements:** Figma has no Subject
field and no "To" field; Figma categories are chips (Transport / Fees /
Academics / Other) while AppW's are a backend-enum dropdown; Figma has
3 priorities (AppW adds "urgent"); button label differs. The spec
follows Figma: no Subject field, no "To" field, the four Figma category
chips and three Figma priority chips, button "Submit ticket". Where Figma
is silent (validation, what happens after submit), the builder follows
AppW: description is required ("Describe the issue"), on success show
"Ticket raised successfully." and return to P-13 with the list reloaded.
Do not add a Subject or "To" field unless the user asks for them.

---

## 9. Existing parent screens — Figma vs Flutter (one line each)

These eight screens already exist in the app. None of them matches its
Figma frame; the differences below are what a later alignment pass would
have to close. They are listed here so the builder does not "fix" them
as part of this spec (out of scope) and does not copy their divergent
data into the new screens.

- **Home (P-03) — DIFFERS.** Flutter shows "Good Morning, Mrs. Singh /
  Riya's School Dashboard", a sun icon, the `girl_backpack.webp` hero
  image, a "Riya Singh / Class 8 • Section A" card and a 3 × 3
  quick-action grid (Attendance, Grades, Homework → SimpleDetailScreen,
  Timetable, Fees, Messages, Circulars, Events, More); Figma has a
  gradient greeting hero ("Good morning, Aarav Sharma / Class 8A ·
  Greenwood High") with a 94% attendance ring, sibling chips (Aarav /
  Diya · 5B), stat tiles (94% Attendance, A- Avg grade, 3 Homework due),
  a "Due next" section (Algebra + Solar System rows) and an Announcements
  section — different child, data and layout throughout.
- **Fees (P-06) — DIFFERS.** Flutter "Fees & Payments" shows "₹12,500 /
  Total Fee (Term 2)", the `books_stack.webp` image, a "Pay Now" button
  whose tap shows the snackbar "Online payment is not part of this UI
  sample.", and four rows (Fee Summary, Payment History, Download
  Receipt, Fee Calendar) opening SimpleDetailScreen; Figma has "Paid
  ₹42,000 / This academic year" and "Due ₹8,500 / For Oct–Nov 2026"
  tiles plus three invoice rows (REC-2026-1042 / -0987 / -0911, ₹8,500
  each) that open P-07.
- **Attendance (P-08) — DIFFERS.** Flutter shows November 2026 with a
  This Month / Overall segmented toggle, today = 27th (blue outline),
  absent = 21st (rose fill), and the legend Present (22) / Absent (2) /
  Holiday (6); Figma is October 2026 with a gradient 94% hero ("Present
  19 · Absent 1 · Leave 1"), a dot-marked calendar (absent 8th, leave
  14th, today 22nd in an indigo-soft circle) and a 2-entry day-by-day
  list (Thu 8 Oct Absent — Mathematics 9:00–9:45 AM; Wed 7 Oct Present —
  English 10:00–10:45 AM).
- **Timetable (P-11) — DIFFERS.** Flutter has Mon–Fri filter chips but
  only Wednesday carries a schedule (6 lessons, 08:50 AM–12:40 PM, room
  numbers, subject icons; other days show "No timetable listed for {day}
  in this sample."); Figma is Thursday 22 October with 5 classes (8:00
  AM–12:15 PM), a teacher name per class (Ms. Priya Nair, Mr. Rohan
  Mehta, Ms. Ananya Iyer, Mr. Vikram Singh, Ms. Kavya Reddy), a "Today"
  pill, a gradient selected Thu tab with a white dot, and a lunch-break
  card (12:15–1:00 PM).
- **Messages (P-16) — DIFFERS.** Flutter has All / Teachers / School
  filter chips and 4 role-named threads (Maths Teacher "Homework for
  Chapter 7 is…" 10:24 AM, Class Teacher "PTM schedule and details…"
  Yesterday, School Admin "Winter uniform notice…" 22 Nov, Science
  Teacher "Lab activity on Friday…" 21 Nov); Figma has the subtitle "4
  conversations" and 4 named people (Ms. Priya Nair "Aarav did very well
  today." unread 2, Mr. Arjun Mehta "Homework is on PAGE 42." unread 1,
  Ms. Kavya Iyer "Diya's project due Friday." Yesterday, School Office
  "Fee receipt for October ready." Mon) with divider lines and no
  filters.
- **Chat thread (P-17) — DIFFERS.** Flutter's `ChatThreadScreen` is
  generic: it starts from the tapped thread's preview as the only
  message, has no date chip or per-message timestamps, sage/white
  bubbles, and a plain "Type a message" field with a send icon; Figma is
  the fixed 5-message Ms. Priya Nair conversation ("Good morning! Aarav
  did very well in the maths test today. He scored 18 out of 20." 9:41
  AM, etc.) with a "Today" pill, timestamps, indigo-gradient own-bubbles
  and a 48 px indigo circular send button.
- **Profile (P-18) — DIFFERS.** Flutter shows "Riya Singh / Class 8 •
  Section A" with a photo avatar and rows (My Children, Notifications,
  Documents, App Settings, Help & Support) opening SimpleDetailScreen;
  Figma is parent Rajesh Sharma with a centred gradient "RS" avatar,
  "+91 98765 43210 · Greenwood High", a Contact card (Name / Phone /
  Email rajesh.sharma@gmail.com / Relation Father), a Children card
  (Aarav Sharma Class 8A with "Current" pill, Diya Sharma Class 5B), a
  2-column Student details card (Full name, Class 8A, Roll no. 12,
  Admission no. GHS-2021-048, Date of birth 12 Mar 2013, Gender Male,
  Blood group O+, Academic year 2026–27, Address "12, Rosewood Enclave,
  Sector 45"), a School card ("Greenwood High", "School ID: GHS-0142")
  and a red Sign out button (→ P-01 Login).
- **More menu (P-19) — DIFFERS.** Flutter's `MoreServicesScreen` ("More
  Services", the School tab) lists Events, Transport, Library, Health,
  Certificates, Leave Request, Gallery, Feedback, each opening
  SimpleDetailScreen; Figma's "More" has an "Aarav Sharma · 8A" chip and
  7 rows (Timetable, Attendance, Results, Notifications, Help desk,
  Messages with badge 2, Profile) plus a "Simpedu · v2.4.1" footer and
  the floating pill nav.

### 9.1 How the new screens connect to the existing shell

The Figma bottom nav (Home / Homework / Fees / More, floating pill at
y = 764) is **not** the app's navigation. The app's `HomeShell` is a
5-tab `BottomNavigationBar` (Home / Academics / School / Messages /
Profile) with an `IndexedStack`; tabs are switched with `onSelectTab`
and detail screens are pushed with `onPush`. The new screens therefore
cannot use the Figma nav as drawn. The Figma prototype links in §§3–8
are the canonical *destinations*; the builder wires them into the app
like this:

| Figma link | App wiring |
|---|---|
| P-01 Sign in → P-03 Home | Entry flow decision (see §11) — the app currently opens on `RoleSelectScreen` with no auth |
| P-04 rows → P-05; P-06 rows → P-07; P-09 rows → P-10; P-13 rows → P-14 | `onPush` from the list screen to the new detail screen, passing the tapped item |
| P-05 / P-07 / P-10 / P-14 / P-15 back → list | Standard `AppBar` back button (no Figma back circle) |
| P-13 FAB → P-15; P-15 submit → P-13 | `onPush` to the create screen; submit pops back to the list (list reloads, AppW behaviour) |
| P-02 Update password → P-03 Home | Entry flow decision (see §11) |
| Bottom nav Home / Homework / Fees / More | **No direct equivalent.** Suggested entry points (builder to confirm): Academics tab rows → P-04 Homework and P-09 Results (replacing the current SimpleDetailScreen rows for Homework / Progress Report); Home quick-action "Homework" → P-04 (today it opens SimpleDetailScreen); Fees screen invoice rows → P-07 (today Fees has no invoice rows — the Figma P-06 invoice list is part of the §9 Fees difference, out of scope); P-12 Notifications and P-13 Help desk have no host in the current shell — the Home bell opens `AnnouncementsScreen` today and Profile has a "Notifications" row opening SimpleDetailScreen. Adding them needs a shell decision (new More-menu rows, or a P-19 More menu build) — do not invent the host; flag it in the build report |

---

## 10. Figma ↔ Simpedu_AppW disagreements (summary)

Where the two sources disagree, the spec follows Figma unless a row says
otherwise. This table is the complete list found while cross-checking.

| Screen | Figma | Simpedu_AppW | Spec follows |
|---|---|---|---|
| P-00 Splash | Tagline "Attendance, homework and fees — in one place."; "S" text tile; footer "Greenwood High · Parent & Teacher app"; static | Tagline "Your daily school companion"; real app icon 96 px; white spinner; no footer | Figma |
| P-01 Login | Tagline "Sign in to see your child's school day."; prefilled fields "+91 98765 43210" / "••••••••"; role pill (Parent black); "Forgot password?" indigo link, no destination; demo hint card | Tagline "Sign in with your phone number to continue."; empty fields + hints; SegmentedButton with icons; 10-digit + required validation; show/hide password; footer plain text "Forgot your password? Contact your school office to reset it."; no demo hint | Figma for copy/layout; AppW for validation behaviour (§3.2) |
| P-02 Change password | Subtitle "Your account was created with a default password.…"; rule "8 or more characters with a mix of letters and numbers." | Subtitle "Your account is still using its default password.…"; rule min 6 characters; errors "Choose a new password." / "Use at least 6 characters." / "The new passwords do not match."; success "Password updated. Welcome!" | Figma copy + 8-char rule; AppW error/success strings (§3.3) |
| P-04 Homework | 4 rows (Algebra, Diwali, Solar System, French Revolution), fixed Nov 2026 dates; footer "Showing 4 of 4 · Pull to refresh" | 3 demo rows (Fractions worksheet, Plant cell diagram, Essay: My favourite festival), relative dates; skeleton/error/empty states | Figma data; AppW states |
| P-05 Homework detail | Attachment card (Linear-Equations-Worksheet.pdf, 2 pages · 1.2 MB); due line with "Submit before 8:00 AM" | No attachment section; "Details" heading; fallback "No additional details were provided by the teacher." | Figma (attachment built); AppW fallback string |
| P-07 Invoice detail | "Receipt no. REC-2026-1042" 14pt line; sections "Breakup" / "Payment details"; "Total paid"; Late fee always shown (₹0) | AppBar "Receipt REC-2026-1042"; hero card; sections "Line items" / "Payment"; "Total"; Late fee only when > 0; demo invoices RCP-2026-120/119/118 @ ₹4,000 | Figma |
| P-09 Results | Trend card always shown; "+14.0 pts"; 4-point polyline; score badge always indigo-soft | Trend hidden when < 3 exams (code) though the comment says "only one exam"; "+14 pts"; sparkline with gradient fill; badge tone by percentage; demo: 3 exams, 4 subjects, /50 | Figma (always show trend) — threshold is an open question, §11 |
| P-10 Exam detail | Summary "493 of 600 marks · Grade A"; per-subject rows: name + "N / 100" + indigo bar; no grade pill, rank or remarks | Hero "82% average · 6 subjects"; "Subject-wise marks" heading; rows add Grade pill, %, tone-coloured bar, optional rank/remarks | Figma |
| P-12 Notifications | Unread dot top-right (8 px); no "Mark all read"; no tap behaviour; no empty state; 5 fixed items | Leading 10 px dot; "Mark all read" action; tap marks read; "N unread" header; empty state "All caught up"; 3 demo items | Figma layout/copy; AppW behaviour + states |
| P-13 Help desk | Gradient circle FAB "+"; row subtitle = date only; status pill tones warn/ok | Black extended FAB "New ticket"; row subtitle "ticketId · Category · date"; status pill tones info/success/error; 2 demo tickets | Figma layout/copy; AppW states + reload-after-create |
| P-14 Ticket detail | Category + Priority in status card (2-col); "Last update · 20 Oct 2026 — School office" line; no "To" | "Details" card with To / Category / Priority / Raised / Updated; no last-update line | Figma |
| P-15 Create ticket | No Subject, no "To"; Category chips (Transport/Fees/Academics/Other); 3 priorities; button "Submit ticket" | Subject (required) + "To" dropdown + Category dropdown (backend enums) + 4 priorities (adds urgent); button "Raise ticket"; success "Ticket raised successfully." | Figma form; AppW validation + success behaviour |

---

## 11. Build notes and open items

**Suggested implementation shape** (house style, §1.3): add the twelve
screens as widget classes in `lib/main.dart` — suggested names
`SplashScreen`, `LoginScreen`, `ChangePasswordScreen`, `HomeworkScreen`,
`HomeworkDetailScreen`, `InvoiceDetailScreen`, `ResultsScreen`,
`ExamDetailScreen`, `NotificationsScreen`, `HelpDeskScreen`,
`TicketDetailScreen`, `CreateTicketScreen`. Detail screens take the
tapped item as a constructor parameter (following `ChatThreadScreen`,
which takes name/preview/time/color/bg). Mock data goes in the existing
`_mockData` map pattern or a small shared const section next to it —
the teacher side already does this with `TeacherData`; do not scatter
the Figma strings through the widgets. Widget tests go in
`test/school_test.dart` following the existing pattern; add 390 × 844
goldens only if following the existing golden pattern.

**"Not specified in design" — complete list (do not invent):**
- P-00 splash duration / auto-advance trigger; AppW advances when the
  session restore finishes.
- P-01 "Forgot password?" destination; AppW has no reset screen either
  (plain text "Contact your school office to reset it.").
- P-01 failed-sign-in behaviour; AppW shows a snackbar with the error.
- P-02 validation error strings beyond AppW's (with Figma's 8-char rule).
- P-05 descriptions and attachments for homework rows 2–4.
- P-07 breakup and payment facts for invoices REC-2026-0987 and
  REC-2026-0911.
- P-09 trend behaviour with fewer than 3 exams (see open question below).
- P-12 tap behaviour on a notification row (AppW: marks read — adopted).
- P-12 "Mark all read" and empty state (AppW — adopted).
- P-13 empty state when a filter matches nothing (AppW: "Nothing here" —
  adopted) and when there are no tickets at all (AppW: "No tickets yet /
  Raise a ticket if you need help from the school office." — adopted).
- P-14 category / priority / description / last-update for tickets 2–3.
- P-15 submit validation beyond "Description is required" (AppW).
- P-15 what a created ticket's ID is (AppW demo returns "TKT-1050" for
  a created ticket; Figma specifies nothing — the new ticket appears in
  the P-13 list on return, with an ID only if the backend supplies one).

**Open questions for the parent (not decided in this spec):**
1. **Entry flow:** the app currently opens on `RoleSelectScreen` with no
   auth. P-00/P-01/P-02 only make sense if the app gains a first-launch
   login flow (Figma demo-mode sign-in) and a sign-out path back to P-01
   (P-18 Sign out → P-01, §9). Build the three screens as specified, but
   whether they become the app entry point is a parent decision.
2. **Trend-card threshold (P-09):** Figma always shows the trend card;
   Simpedu_AppW hides it below 3 exams (its comment says below 2 — the
   code and comment disagree with each other). The spec follows Figma
   (always show). The parent's call is still pending.
3. **Shell hosts for P-12 and P-13:** neither has an entry point in the
   current 5-tab shell (§9.1). Options are new rows in the School tab,
   a P-19 More menu build, or the Figma floating pill nav — parent
   decision.
4. **Persona (§2.1):** the spec substitutes Riya Singh for Figma's Aarav
   Sharma, following the app. If the parent prefers Figma/AppW's Aarav
   Sharma identity for the parent side, every substitution in §2.1
   reverses in one place.
5. **Gradient CTAs (§8.1, §8.3):** Figma's P-13 FAB and P-15 submit are
   gradient; the spec renders them in the black house CTA. One-line
   change if the parent prefers the gradient.

**Figma inconsistencies preserved, not fixed:** P-12 notification 3
(₹4,500 vs ₹8,500 receipt); P-09 trend (4 points, 3 rows); P-04 due
strings use "Due Fri, 21 Nov 2026" while P-03 home rows say "Due Fri, 21
Nov" (no year); bottom-nav active tab "More" on P-08/P-09/P-12/P-13.
