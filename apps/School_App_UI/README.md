# School_App_UI

School app UI for Simpedu — 16 parent + 10 teacher screens.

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
2 messages, 8 quick actions, Today's Classes), Classes (VIII-A 42,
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
is still unverified. Action buttons that have no backend in a UI sample
(Manage Classes, Mark Attendance, Assign Homework, Enter Marks,
Generate Report, New Announcement, compose) show a short "not part of
this UI sample" note instead of doing nothing.
