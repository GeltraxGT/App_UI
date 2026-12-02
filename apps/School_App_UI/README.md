# School_App_UI

School app UI for Simpedu — the full Figma set: 20 parent + 11 teacher
screens, all built and wired (see "Full Figma build" below).

- `BASELINE.md` — Flutter baseline, verified 2026-11-22 (analyze 0 issues, tests 20/20), plus the redesign done in Simpedu_AppW.
- `DESIGN_TOKENS.md` — design tokens, single source of truth (colours, type, shape, 31 frames at 390×844).

## Fresh Flutter UI — built 2026-11-27

Standalone rebuild of the 9-screen watercolor parent UI from the reference
image (package `school_app_ui`, single `lib/main.dart`): Home, Academics,
Attendance, Fees & Payments, Timetable, Announcements, Messages, More
Services, Profile — 5-tab bottom nav, all screens reachable by tapping,
sample data exactly as the reference. Four watercolor illustrations in
`assets/images/` (girl with backpack, girl reading, portrait avatar, book
stack). Verified: `flutter analyze` 0 issues, `flutter test` 11/11 green
(incl. 390×844 home golden), `flutter build web` succeeds. Live look on a
real phone is still unverified.

## Teacher Portal — added 2026-11-30

The app now opens on a **role selector** ("Choose your view"): **Teacher
Portal** or **Parent**. Switch back anytime from the swap button on either
home screen, or the "Switch to Parent view" row in the teacher More
screen.

Teacher side (same cream paper + card language, warm brown accent instead
of sage): Teacher Portal home (Ms. Sharma, Class Teacher VIII-A,
Greenwood Public School — 42 students, 3 classes, 7 pending tasks,
2 messages, 10 quick actions, Today's Classes), Classes (VIII-A 42,
VIII-B 40, VII-A 38, VII-B 37), Class VIII-A detail (Overview /
Students / Attendance / Marks tabs, 42 total, 96% avg. attendance,
Today's Activity), Timetable (Nov 24 – Nov 30, Mon 24 schedule),
Attendance (96%, 40 present / 1 absent / 1 leave, 4-day history),
Homework (Chapter 5, Practice Set – Algebra, Revision Worksheet),
Marks & Results (Unit Test 1: Maths 82, Science 78, English 88,
Social Science 76, Computer 92), Messages (Class VIII-A, Riya Mehta,
Parent – Aarav S., Teaching Staff), Announcements (Unit Test on Friday,
Science Exhibition, PTM – 30 Nov), More (Lesson Plans, Study Material,
Leave & Requests, Calendar, Reports, Settings). 5-tab teacher nav:
Home, Classes, Academics (hub), Communication, More.

New image: `assets/images/teacher_portrait.jpg` (watercolor teacher with
books and trees, same style as the parent illustrations).

Verified: `flutter analyze` 0 issues, `flutter test` 24/24 green
(11 parent + 11 teacher + 2 goldens at 390×844: role selector and
teacher home), `flutter build web` succeeds. Live look on a real phone
is still unverified.

## Teacher Portal — complete with mock data (2026-11-30)

Every teacher screen now has full mock data and working actions — no
"not part of this UI sample" placeholders left on the teacher side.
Shared data lives in `TeacherData` at the top of `lib/main.dart` so
screens never drift: a 42-student Class VIII-A roster (Riya Mehta is
roll 12, Aarav Sharma roll 4), 8 classes, per-class attendance, a
10-day history per class, and the full Mon–Sat timetable.

- **Classes:** My Classes (4) / All Classes (8: VI-A/B, IX-A/B added);
  Manage Classes lists the classes and Add Class really adds one.
- **Class detail:** Students tab lists the full roster with roll
  numbers and attendance; Overview and Attendance use the class's
  own numbers.
- **Timetable:** all six days have schedules, with an icon per subject.
- **Attendance:** class and date chips open pickers and update the
  summary; Mark Attendance opens the roster with Present / Absent /
  Leave toggles per student and Save; history View All shows 10 days.
- **Homework:** Completed tab lists submitted work; Assign Homework
  opens a form and adds the item.
- **Marks:** Enter Marks opens the roster with steppers per student
  and a live class average; Generate Report opens a class report
  (overall average 83%, highest/lowest subjects, subject bars, grade
  distribution, topper).
- **Messages:** compose opens a form and the new thread appears at
  the top of the list.
- **Announcements:** Drafts lists two drafts with Publish buttons;
  New Announcement opens a form and publishes to the list.
- **Lesson Plans:** weekly plans with Completed / In progress /
  Planned pills, plus Add.
- **Study Material:** files grouped by subject; tapping one opens
  its detail page.
- **More:** Reports opens the class report; Lesson Plans and Study
  Material open their screens; Profile opens the teacher profile
  (gradient hero, details, red Sign out back to Login); Leave &
  Requests opens the leave screen (12-day balance, apply form, request
  list); Calendar shows the November events; Settings has working
  toggles. Fee collection and Capture photos are on the home quick
  actions (10 total) as well.

Verified: `flutter analyze` 0 issues, `flutter test` 39/39 green
(11 parent + 26 teacher + 2 goldens), `flutter build web` succeeds.
Live look on a real phone is still unverified. Pushed to GitHub
(remote main `d22e054`).

## Full Figma build — 2026-12-02

The whole 31-frame Figma set is now built and wired; no generic detail
page or "not part of this UI sample" placeholder is left anywhere.
`SimpleDetailScreen` has been deleted. Specs live in
`docs/spec-parent.md` (1,077 lines) and `docs/spec-teacher.md`
(635 lines); Figma governs copy and data, `~/workspace/work/Simpedu_AppW`
was used only where Figma is silent. Shared tokens, row widgets and
`TeacherData` moved out of `lib/main.dart` into `lib/shared.dart`;
the new screens live in `lib/screens/`.

- **Entry flow:** Splash (gradient, ~2 s) → Login (mock — any phone
  number + password signs in; role picker Parent/Teacher; Forgot
  password → Change password, 8+ characters, "Password updated") →
  role selector. Sign out from the teacher profile returns to Login.
- **Parent, new:** Homework (All/Due/Overdue/Done filters) + detail,
  Results (trend 82%, +14.0 pts, 4-point chart) + Exam detail
  (Half Yearly 493/600, 6 subjects), Notifications (5 cards, 2 unread,
  mark-read) + notice detail (also used for Announcements rows),
  Invoice detail (breakup, payment details), Fee Summary / Payment
  History / Receipts / Fee Calendar, Help desk (tickets, detail with
  replies, create ticket), Events / Transport / Library / Health /
  Certificates / Leave Request / Gallery / Feedback, My Children /
  Documents / App Settings (change password, help desk), Study
  Material (+ file detail), Syllabus, Progress Report. The Fees Pay
  button now opens a mock payment sheet (UPI/Card/Cash, demo only).
- **Teacher, new:** Fee collection (summary tiles, Record payment on
  Pending rows only), Capture photos (mock upload state machine —
  no camera is used), Profile (gradient hero, initials avatar, Sign
  out), Leave & Requests, Calendar (November events), Settings,
  Study-material file detail.
- **Notes:** persona is Riya Singh / Ms. Sharma throughout (Figma's
  Aarav Sharma / Ms. Priya Nair were substituted per the specs).
  Figma inconsistencies are preserved, not reconciled (P-06's due
  ₹8,500 vs the paid REC-2026-1042 for the same Oct–Nov months;
  P-12's ₹4,500 receipt vs the ₹8,500 fee). Fee Calendar's Dec–Jan
  and Feb–Mar dues follow the 2-month ₹8,500 cycle — derived, not
  from Figma. The trend card shows with all 3 exams (the "hidden
  with one exam" threshold is still an open product call).

Verified: `flutter analyze` 0 issues, `flutter test` 118/118 green
(39 existing + 67 new screen tests + 12 wiring tests; 2 goldens
regenerated and visually checked at 390×844), `flutter build web`
succeeds. Live look on a real phone is still unverified. Pushed to
GitHub (remote main `5765968`).
