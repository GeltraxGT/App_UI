import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

void main() {
  runApp(const SchoolApp());
}

/// Simpedu School ERP — parent app UI, rebuilt from the reference design.
///
/// 9 parent screens: Home, Academics, Attendance, Fees & Payments,
/// Timetable, Announcements, Messages, More Services, Profile. Bottom nav
/// has 5 tabs (Home, Academics, School, Messages, Profile); the School
/// tab opens More Services. All sample data is exactly what the
/// reference shows.
///
/// The app opens on a role selector (RoleSelectScreen): Teacher Portal or
/// Parent. The teacher side adds 10 screens in the same style with a
/// brown accent: Teacher Portal home, Classes, Class VIII-A detail,
/// Timetable, Attendance, Homework, Marks & Results, Messages,
/// Announcements, More — with a 5-tab shell (Home, Classes, Academics,
/// Communication, More).
///
/// Style: warm cream paper background, soft sage-green accent, rounded
/// cards (16-20px), gentle shadows. Material Icons only. The four
/// illustrations in assets/images are watercolor-style AI illustrations.
class SchoolApp extends StatelessWidget {
  const SchoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simpedu School ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.paper,
        colorScheme: const ColorScheme.light(
          primary: AppColors.sageDark,
          secondary: AppColors.sage,
          surface: AppColors.card,
          onPrimary: Colors.white,
          onSurface: AppColors.ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.paper,
          foregroundColor: AppColors.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.card,
          selectedItemColor: AppColors.sageDark,
          unselectedItemColor: AppColors.muted,
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
          selectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          elevation: 8,
        ),
      ),
      home: const RoleSelectScreen(),
    );
  }
}

class AppColors {
  static const paper = Color(0xFFFBF6EC);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF2B2620);
  static const muted = Color(0xFF8A7F70);
  static const sage = Color(0xFF7A9B76);
  static const sageDark = Color(0xFF5F7F5B);
  static const sageSoft = Color(0xFFE7EFE3);
  static const amber = Color(0xFFD99A2B);
  static const amberSoft = Color(0xFFFBF0D3);
  static const rose = Color(0xFFD96C4F);
  static const roseSoft = Color(0xFFFBE3DC);
  static const blue = Color(0xFF5B7DB8);
  static const blueSoft = Color(0xFFE3EBF7);
  static const teal = Color(0xFF4E9A8F);
  static const tealSoft = Color(0xFFDFF0EC);
  static const violet = Color(0xFF7C6BB5);
  static const violetSoft = Color(0xFFEDE7F6);
  static const pink = Color(0xFFC96A8B);
  static const pinkSoft = Color(0xFFFBE7EF);
  static const line = Color(0xFFE5DCCB);
}

typedef PushPage = void Function(Widget page);

/// The 5-tab shell. School tab opens More Services.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0; // 0 home, 1 academics, 2 school, 3 messages, 4 profile

  void _selectTab(int index) => setState(() => _index = index);

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onSelectTab: _selectTab, onPush: _push),
      AcademicsScreen(onPush: _push),
      MoreServicesScreen(onPush: _push),
      MessagesScreen(onPush: _push),
      ProfileScreen(onPush: _push),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _selectTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Academics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: 'School',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Small tinted icon tile used in rows and grids.
Widget iconTile(IconData icon, Color color, Color bg, {double size = 48}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color, size: 24),
  );
}

/// Liquid-glass surface: frosted blur, translucent tint and a light rim.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.7),
                Colors.white.withValues(alpha: 0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A white card row: leading widget, title + subtitle, chevron. Taps open
/// the matching screen.
class RowCard extends StatelessWidget {
  const RowCard({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded filter chips (All / Teachers / School, ...).
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: options.map((option) {
        final isSelected = option == selected;
        return ChoiceChip(
          label: Text(option),
          selected: isSelected,
          onSelected: (_) => onSelected(option),
          selectedColor: AppColors.sage,
          backgroundColor: AppColors.card,
          labelStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.ink,
          ),
          side: BorderSide(color: isSelected ? AppColors.sage : AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          showCheckmark: false,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        );
      }).toList(),
    );
  }
}

/// Detail page for rows that have no dedicated screen yet. Shows only the
/// title and subtitle from the reference — no invented data.
class SimpleDetailScreen extends StatelessWidget {
  const SimpleDetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 15, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.sageDark),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    subtitle,
                    style: const TextStyle(fontSize: 14, color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._rows(),
        ],
      ),
    );
  }

  // Mock list rows so each screen shows what real data would look like.
  // ponytail: static mock map, swap for real data when the API exists.
  static const Map<String, List<List<String>>> _mockData = {
    'Homework': [
      ['Maths — Chapter 7 exercises', 'Due 2 Dec'],
      ['English — Essay on "My Hero"', 'Due 3 Dec'],
      ['Science — Lab report: Light', 'Submitted'],
    ],
    'Study Material': [
      ['Maths — Algebra notes (PDF)', '2.1 MB'],
      ['Science — Light chapter slides', '4.8 MB'],
      ['Hindi — Vyakaran worksheet', '0.6 MB'],
    ],
    'Syllabus': [
      ['Maths — Algebra, Geometry', 'Term 2'],
      ['Science — Light, Electricity', 'Term 2'],
      ['English — Grammar, Literature', 'Term 2'],
    ],
    'Progress Report': [
      ['Term 1 — Overall', '86%'],
      ['Term 1 — Class rank', '4 of 42'],
      ['Attendance this term', '94%'],
    ],
    'Events': [
      ['Annual Sports Day', '5 Dec, 9 AM'],
      ['Science Fair', '12 Dec, 10 AM'],
      ['PTM', '30 Nov, 9 AM – 1 PM'],
    ],
    'Transport': [
      ['Bus 12 — Sector 21 route', 'Arrives 7:20 AM'],
      ['Driver: Ramesh Kumar', '+91 98xxx xx210'],
      ['Current bus status', 'On route'],
    ],
    'Library': [
      ['Wings of Fire', 'Due 1 Dec'],
      ['The Jungle Book', 'Returned 22 Nov'],
    ],
    'Health': [
      ['Last checkup', '10 Nov'],
      ['Vaccinations', 'Up to date'],
      ['Allergies', 'None recorded'],
    ],
    'Certificates': [
      ['Bonafide certificate', 'Ready'],
      ['ID card', 'Valid till Mar 2027'],
      ['Transfer certificate', 'Not requested'],
    ],
    'Leave Request': [
      ['Sick leave — 18 Nov', 'Approved'],
      ['Family function — 2 Dec', 'Pending'],
    ],
    'Leave & Requests': [
      ['Sick leave — 18 Nov', 'Approved'],
      ['Family function — 2 Dec', 'Pending'],
    ],
    'Calendar': [
      ['Annual Sports Day', '5 Dec, 9 AM'],
      ['Science Fair', '12 Dec, 10 AM'],
      ['Winter break begins', '24 Dec'],
    ],
    'Gallery': [
      ['Sports Day 2026', '48 photos'],
      ['Diwali celebration', '32 photos'],
    ],
    'Feedback': [
      ['Canteen menu', 'Sent 15 Nov'],
      ['Bus timing', 'Reviewed'],
    ],
    'My Children': [
      ['Riya Singh — Class 8, Section A', 'Linked'],
    ],
    'Notifications': [
      ['Fee reminder — Term 2', '2 h ago'],
      ['Attendance marked: Present', 'Today'],
      ['Winter uniform notice', '22 Nov'],
    ],
    'Documents': [
      ['Student ID card', 'PDF'],
      ['Fee receipt — Oct 2026', 'PDF'],
      ['Report card — Term 1', 'PDF'],
    ],
    'App Settings': [
      ['Language', 'English'],
      ['Theme', 'Light'],
      ['Notifications', 'On'],
    ],
    'Help & Support': [
      ['Call the school office', '+91 11 xxxx xxxx'],
      ['Email support', 'help@school.example'],
    ],
  };

  List<Widget> _rows() {
    final rows = _mockData[title] ?? const <List<String>>[];
    return [
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    row[0],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  row[1],
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}

/// Rounded hero image used at the top of several screens.
Widget heroImage(
  String asset,
  double height, {
  Alignment alignment = Alignment.center,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Image.asset(
      asset,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      alignment: alignment,
    ),
  );
}

const double sidePadding = 20;

/// Screen 1 — Home. Greeting, hero illustration, student card, 9 quick
/// actions. Tiles open the matching screen; Grades / Messages / Events /
/// More switch to the matching tab.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSelectTab,
    required this.onPush,
  });

  final ValueChanged<int> onSelectTab;
  final PushPage onPush;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'S',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Simpedu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'School ERP',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.swap_horiz),
                  color: AppColors.ink,
                  tooltip: 'Switch view',
                ),
                IconButton(
                  onPressed: () => onPush(const AnnouncementsScreen()),
                  icon: const Icon(Icons.notifications_outlined),
                  color: AppColors.ink,
                ),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onPush(ProfileScreen(onPush: onPush)),
                  child: const CircleAvatar(
                    radius: 20,
                    backgroundImage: AssetImage(
                      'assets/images/girl_portrait.webp',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good Morning,',
                        style: TextStyle(fontSize: 16, color: AppColors.muted),
                      ),
                      Text(
                        'Mrs. Singh',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Riya's School Dashboard",
                        style: TextStyle(fontSize: 14, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.amberSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wb_sunny,
                    color: AppColors.amber,
                    size: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Portrait photo: height scales with the phone so the home screen fits one screen.
            // ponytail: fixed fraction of screen height, no per-device tuning.
            heroImage(
              'assets/images/girl_backpack.webp',
              (MediaQuery.sizeOf(context).height * 0.16).clamp(120.0, 200.0),
              alignment: const Alignment(0, -0.3),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: AssetImage(
                      'assets/images/girl_portrait.webp',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Riya Singh',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Class 8 • Section A',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 8,
              // Wider cells so all three rows fit above the bottom nav on phones.
              childAspectRatio: 1.25,
              children: [
                _QuickAction(
                  icon: Icons.check_circle_outline,
                  color: AppColors.sageDark,
                  bg: AppColors.sageSoft,
                  label: 'Attendance',
                  onTap: () => onPush(const AttendanceScreen()),
                ),
                _QuickAction(
                  icon: Icons.grade_outlined,
                  color: AppColors.amber,
                  bg: AppColors.amberSoft,
                  label: 'Grades',
                  onTap: () => onSelectTab(1),
                ),
                _QuickAction(
                  icon: Icons.menu_book_outlined,
                  color: AppColors.rose,
                  bg: AppColors.roseSoft,
                  label: 'Homework',
                  onTap: () => onPush(
                    const SimpleDetailScreen(
                      title: 'Homework',
                      subtitle: 'Assignments from teachers',
                    ),
                  ),
                ),
                _QuickAction(
                  icon: Icons.calendar_month_outlined,
                  color: AppColors.blue,
                  bg: AppColors.blueSoft,
                  label: 'Timetable',
                  onTap: () => onPush(const TimetableScreen()),
                ),
                _QuickAction(
                  icon: Icons.currency_rupee,
                  color: AppColors.teal,
                  bg: AppColors.tealSoft,
                  label: 'Fees',
                  onTap: () => onPush(const FeesScreen()),
                ),
                _QuickAction(
                  icon: Icons.chat_bubble_outline,
                  color: AppColors.violet,
                  bg: AppColors.violetSoft,
                  label: 'Messages',
                  onTap: () => onSelectTab(3),
                ),
                _QuickAction(
                  icon: Icons.description_outlined,
                  color: AppColors.pink,
                  bg: AppColors.pinkSoft,
                  label: 'Circulars',
                  onTap: () => onPush(const AnnouncementsScreen()),
                ),
                _QuickAction(
                  icon: Icons.event_outlined,
                  color: AppColors.amber,
                  bg: AppColors.amberSoft,
                  label: 'Events',
                  onTap: () => onSelectTab(2),
                ),
                _QuickAction(
                  icon: Icons.grid_view,
                  color: AppColors.sageDark,
                  bg: AppColors.sageSoft,
                  label: 'More',
                  onTap: () => onSelectTab(2),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.bg,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 2 — Academics. Header illustration, then the five rows. Each row
/// opens its detail page.
class AcademicsScreen extends StatelessWidget {
  const AcademicsScreen({super.key, required this.onPush});

  final PushPage onPush;

  void _open(String title, String subtitle) {
    onPush(SimpleDetailScreen(title: title, subtitle: subtitle));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Academics',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Riya • Class 8',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            heroImage('assets/images/girl_reading.webp', 150),
            const SizedBox(height: 20),
            RowCard(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.roseSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'A+',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rose,
                  ),
                ),
              ),
              title: 'Grades & Results',
              subtitle: 'View test, exam and term results',
              onTap: () =>
                  _open('Grades & Results', 'View test, exam and term results'),
            ),
            RowCard(
              leading: iconTile(
                Icons.menu_book_outlined,
                AppColors.amber,
                AppColors.amberSoft,
              ),
              title: 'Homework',
              subtitle: 'Assignments from teachers',
              onTap: () => _open('Homework', 'Assignments from teachers'),
            ),
            RowCard(
              leading: iconTile(
                Icons.note_alt_outlined,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Study Material',
              subtitle: 'Notes, resources and PDFs',
              onTap: () => _open('Study Material', 'Notes, resources and PDFs'),
            ),
            RowCard(
              leading: iconTile(
                Icons.grid_view,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'Syllabus',
              subtitle: 'Subject-wise syllabus',
              onTap: () => _open('Syllabus', 'Subject-wise syllabus'),
            ),
            RowCard(
              leading: iconTile(
                Icons.trending_up,
                AppColors.rose,
                AppColors.roseSoft,
              ),
              title: 'Progress Report',
              subtitle: 'Overall academic performance',
              onTap: () =>
                  _open('Progress Report', 'Overall academic performance'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Screen 3 — Attendance. November 2026 calendar, 92% this month,
/// 22/24 days present, last absent 21 Nov (Medical Leave).
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool _thisMonth = true;

  // November 2026: the 1st is a Sunday, so the grid the reference shows
  // runs Mon 2 – Sun 8, 9 – 15, 16 – 22, 23 – 29, then 30.
  static const List<int> _days = [
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
  ];

  // Weekday of a November 2026 day, Monday = 0. Nov 1 is a Sunday.
  static int _weekday(int day) => (day + 5) % 7;

  static bool _isWeekend(int day) => _weekday(day) >= 5;

  Widget _dayCell(int day) {
    final isToday = day == 27;
    // 21 Nov is the last absent day, per the reference.
    final isAbsent = day == 21;
    final isWeekend = _isWeekend(day);
    final Color textColor;
    BoxDecoration decoration;
    if (isToday) {
      textColor = AppColors.blue;
      decoration = BoxDecoration(
        border: Border.all(color: AppColors.blue, width: 2),
        borderRadius: BorderRadius.circular(10),
      );
    } else if (isAbsent) {
      textColor = AppColors.rose;
      decoration = BoxDecoration(
        color: AppColors.roseSoft,
        borderRadius: BorderRadius.circular(10),
      );
    } else if (isWeekend) {
      textColor = AppColors.sageDark;
      decoration = BoxDecoration(
        border: Border.all(color: AppColors.sage, width: 1.5),
        borderRadius: BorderRadius.circular(18),
      );
    } else {
      textColor = AppColors.ink;
      decoration = const BoxDecoration();
    }
    return Container(
      height: 36,
      alignment: Alignment.center,
      decoration: decoration,
      child: Text(
        '$day',
        style: TextStyle(
          fontSize: 14,
          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _SegmentButton(
                    label: 'This Month',
                    selected: _thisMonth,
                    onTap: () => setState(() => _thisMonth = true),
                  ),
                  _SegmentButton(
                    label: 'Overall',
                    selected: !_thisMonth,
                    onTap: () => setState(() => _thisMonth = false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.chevron_left, color: AppColors.muted),
                SizedBox(width: 12),
                Text(
                  'November 2026',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(width: 12),
                Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _WeekdayLabel('Mon'),
                      _WeekdayLabel('Tue'),
                      _WeekdayLabel('Wed'),
                      _WeekdayLabel('Thu'),
                      _WeekdayLabel('Fri'),
                      _WeekdayLabel('Sat'),
                      _WeekdayLabel('Sun'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.1,
                    children: _days.map(_dayCell).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _LegendDot(color: AppColors.sage, label: 'Present (22)'),
                _LegendDot(color: AppColors.rose, label: 'Absent (2)'),
                _LegendDot(color: AppColors.muted, label: 'Holiday (6)'),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: CircularProgressIndicator(
                            value: 0.92,
                            strokeWidth: 6,
                            backgroundColor: AppColors.sageSoft,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.sage,
                            ),
                          ),
                        ),
                        const Text(
                          '92%',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.sageDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Attendance',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'This Month',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '22 / 24',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Days Present',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.history, size: 18, color: AppColors.muted),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Last Absent: 21 Nov (Medical Leave)',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.sage : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// Screen 4 — Fees & Payments. ₹12,500 Total Fee (Term 2), Pay Now,
/// and the four fee rows.
class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fees & Payments')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            heroImage('assets/images/books_stack.webp', 140),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹12,500',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Total Fee (Term 2)',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Online payment is not part of this UI sample.',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sageDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Pay Now',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            RowCard(
              leading: iconTile(
                Icons.currency_rupee,
                AppColors.sageDark,
                AppColors.sageSoft,
              ),
              title: 'Fee Summary',
              subtitle: 'Breakdown of charges',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SimpleDetailScreen(
                    title: 'Fee Summary',
                    subtitle: 'Breakdown of charges',
                  ),
                ),
              ),
            ),
            RowCard(
              leading: iconTile(
                Icons.history,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Payment History',
              subtitle: 'Past payments & receipts',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SimpleDetailScreen(
                    title: 'Payment History',
                    subtitle: 'Past payments & receipts',
                  ),
                ),
              ),
            ),
            RowCard(
              leading: iconTile(
                Icons.download_outlined,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'Download Receipt',
              subtitle: 'PDF receipts',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SimpleDetailScreen(
                    title: 'Download Receipt',
                    subtitle: 'PDF receipts',
                  ),
                ),
              ),
            ),
            RowCard(
              leading: iconTile(
                Icons.calendar_month_outlined,
                AppColors.rose,
                AppColors.roseSoft,
              ),
              title: 'Fee Calendar',
              subtitle: 'Due dates & reminders',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SimpleDetailScreen(
                    title: 'Fee Calendar',
                    subtitle: 'Due dates & reminders',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Screen 5 — Timetable. Wednesday's six classes, exactly as the
/// reference shows. Other days have no timetable in this sample.
class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  static const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  int _selected = 2; // Wednesday, as in the reference.

  static const List<
    ({
      String start,
      String end,
      String subject,
      String room,
      IconData icon,
      Color color,
      Color bg,
    })
  >
  _wednesday = [
    (
      start: '08:00 AM',
      end: '08:40 AM',
      subject: 'Mathematics',
      room: 'Room 201',
      icon: Icons.calculate_outlined,
      color: AppColors.blue,
      bg: AppColors.blueSoft,
    ),
    (
      start: '08:50 AM',
      end: '09:30 AM',
      subject: 'Science',
      room: 'Room 204',
      icon: Icons.science_outlined,
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
    (
      start: '09:40 AM',
      end: '10:20 AM',
      subject: 'English',
      room: 'Room 202',
      icon: Icons.menu_book_outlined,
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
    (
      start: '10:30 AM',
      end: '11:10 AM',
      subject: 'Social Science',
      room: 'Room 203',
      icon: Icons.public_outlined,
      color: AppColors.rose,
      bg: AppColors.roseSoft,
    ),
    (
      start: '11:20 AM',
      end: '12:00 PM',
      subject: 'Hindi',
      room: 'Room 205',
      icon: Icons.translate_outlined,
      color: AppColors.violet,
      bg: AppColors.violetSoft,
    ),
    (
      start: '12:00 PM',
      end: '12:40 PM',
      subject: 'Computer',
      room: 'Lab 1',
      icon: Icons.computer_outlined,
      color: AppColors.pink,
      bg: AppColors.pinkSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final String day = _days[_selected];
    return Scaffold(
      appBar: AppBar(title: const Text('Timetable')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            FilterChips(
              options: _days,
              selected: day,
              onSelected: (value) {
                setState(() => _selected = _days.indexOf(value));
              },
            ),
            const SizedBox(height: 20),
            if (_selected == 2)
              ..._wednesday.map(
                (lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 72,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.start,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lesson.end,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        iconTile(lesson.icon, lesson.color, lesson.bg),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.subject,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lesson.room,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 40,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No timetable listed for $day in this sample.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Screen 6 — Announcements. Filter chips filter the four notices.
class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  String _filter = 'All';

  static const List<
    ({
      String title,
      String body,
      String time,
      String group,
      IconData icon,
      Color color,
      Color bg,
    })
  >
  _notices = [
    (
      title: 'PTM Notice',
      body: 'PTM will be held on 30 Nov (Sun) from 9 AM to 1 PM.',
      time: '14h ago',
      group: 'Academics',
      icon: Icons.campaign_outlined,
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
    (
      title: 'Annual Day',
      body: 'Annual Day celebration on 12 Dec. More details soon.',
      time: '1d ago',
      group: 'Events',
      icon: Icons.celebration_outlined,
      color: AppColors.blue,
      bg: AppColors.blueSoft,
    ),
    (
      title: 'Winter Uniform',
      body: 'Winter uniform is mandatory from 1 Dec.',
      time: '2d ago',
      group: 'Circulars',
      icon: Icons.checkroom_outlined,
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
    (
      title: 'Holiday Notice',
      body: 'School will remain closed on 26 Nov (Guru Nanak Jayanti).',
      time: '3d ago',
      group: 'Circulars',
      icon: Icons.beach_access_outlined,
      color: AppColors.rose,
      bg: AppColors.roseSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _filter == 'All'
        ? _notices
        : _notices.where((n) => n.group == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            FilterChips(
              options: const ['All', 'Academics', 'Events', 'Circulars'],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 20),
            ...visible.map(
              (notice) => RowCard(
                leading: iconTile(notice.icon, notice.color, notice.bg),
                title: notice.title,
                subtitle: '${notice.body} • ${notice.time}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SimpleDetailScreen(
                      title: notice.title,
                      subtitle: notice.body,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Screen 7 — Messages. Filter chips (All / Teachers / School); tapping
/// a conversation opens its thread.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, required this.onPush});

  final PushPage onPush;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  String _filter = 'All';

  static const List<
    ({
      String name,
      String preview,
      String time,
      String group,
      Color color,
      Color bg,
      bool unread,
    })
  >
  _threads = [
    (
      name: 'Maths Teacher',
      preview: 'Homework for Chapter 7 is…',
      time: '10:24 AM',
      group: 'Teachers',
      color: AppColors.pink,
      bg: AppColors.pinkSoft,
      unread: true,
    ),
    (
      name: 'Class Teacher',
      preview: 'PTM schedule and details…',
      time: 'Yesterday',
      group: 'Teachers',
      color: AppColors.teal,
      bg: AppColors.tealSoft,
      unread: false,
    ),
    (
      name: 'School Admin',
      preview: 'Winter uniform notice…',
      time: '22 Nov',
      group: 'School',
      color: AppColors.blue,
      bg: AppColors.blueSoft,
      unread: false,
    ),
    (
      name: 'Science Teacher',
      preview: 'Lab activity on Friday…',
      time: '21 Nov',
      group: 'Teachers',
      color: AppColors.amber,
      bg: AppColors.amberSoft,
      unread: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _filter == 'All'
        ? _threads
        : _threads.where((t) => t.group == _filter).toList();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Messages',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            FilterChips(
              options: const ['All', 'Teachers', 'School'],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 20),
            ...visible.map(
              (thread) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => widget.onPush(
                      ChatThreadScreen(
                        name: thread.name,
                        preview: thread.preview,
                        time: thread.time,
                        color: thread.color,
                        bg: thread.bg,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: thread.bg,
                            child: Text(
                              thread.name[0],
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: thread.color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  thread.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  thread.preview,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                thread.time,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (thread.unread)
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: AppColors.rose,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// A conversation thread. Shows the preview message from the reference;
/// messages typed here are appended locally.
class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({
    super.key,
    required this.name,
    required this.preview,
    required this.time,
    required this.color,
    required this.bg,
  });

  final String name;
  final String preview;
  final String time;
  final Color color;
  final Color bg;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  late final List<({String text, bool mine})> _messages;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _messages = [(text: widget.preview, mine: false)];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add((text: text, mine: true));
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.bg,
              child: Text(
                widget.name[0],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: widget.color,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    decoration: BoxDecoration(
                      color: message.mine ? AppColors.sageSoft : AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      message.text,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: AppColors.card,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                IconButton(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                  color: AppColors.sageDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 8 — More Services (the School tab). Header illustration, then
/// the eight service tiles. Each tile opens its detail page.
class MoreServicesScreen extends StatelessWidget {
  const MoreServicesScreen({super.key, required this.onPush});

  final PushPage onPush;

  void _open(String title, String subtitle) {
    onPush(SimpleDetailScreen(title: title, subtitle: subtitle));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'More Services',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            heroImage('assets/images/girl_reading.webp', 140),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                _ServiceTile(
                  icon: Icons.event_outlined,
                  color: AppColors.amber,
                  bg: AppColors.amberSoft,
                  title: 'Events',
                  subtitle: 'School events & activities',
                  onTap: () => _open('Events', 'School events & activities'),
                ),
                _ServiceTile(
                  icon: Icons.directions_bus_outlined,
                  color: AppColors.blue,
                  bg: AppColors.blueSoft,
                  title: 'Transport',
                  subtitle: 'Bus routes & tracking',
                  onTap: () => _open('Transport', 'Bus routes & tracking'),
                ),
                _ServiceTile(
                  icon: Icons.local_library_outlined,
                  color: AppColors.teal,
                  bg: AppColors.tealSoft,
                  title: 'Library',
                  subtitle: 'Issue & return books',
                  onTap: () => _open('Library', 'Issue & return books'),
                ),
                _ServiceTile(
                  icon: Icons.favorite_outline,
                  color: AppColors.rose,
                  bg: AppColors.roseSoft,
                  title: 'Health',
                  subtitle: 'Medical records & updates',
                  onTap: () => _open('Health', 'Medical records & updates'),
                ),
                _ServiceTile(
                  icon: Icons.workspace_premium_outlined,
                  color: AppColors.violet,
                  bg: AppColors.violetSoft,
                  title: 'Certificates',
                  subtitle: 'TC, Bonafide, ID card',
                  onTap: () => _open('Certificates', 'TC, Bonafide, ID card'),
                ),
                _ServiceTile(
                  icon: Icons.event_note_outlined,
                  color: AppColors.amber,
                  bg: AppColors.amberSoft,
                  title: 'Leave Request',
                  subtitle: 'Apply for leave online',
                  onTap: () => _open('Leave Request', 'Apply for leave online'),
                ),
                _ServiceTile(
                  icon: Icons.image_outlined,
                  color: AppColors.blue,
                  bg: AppColors.blueSoft,
                  title: 'Gallery',
                  subtitle: 'School photos & albums',
                  onTap: () => _open('Gallery', 'School photos & albums'),
                ),
                _ServiceTile(
                  icon: Icons.feedback_outlined,
                  color: AppColors.teal,
                  bg: AppColors.tealSoft,
                  title: 'Feedback',
                  subtitle: 'Share your suggestions',
                  onTap: () => _open('Feedback', 'Share your suggestions'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // Top-aligned so titles line up across a row even when one
            // subtitle wraps to two lines.
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              iconTile(icon, color, bg, size: 44),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              // Reserve two lines so every tile in a row has the same height.
              SizedBox(
                height: 32,
                child: Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screen 9 — Profile. Student header, then the five profile rows.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onPush});

  final PushPage onPush;

  void _open(String title, String subtitle) {
    onPush(SimpleDetailScreen(title: title, subtitle: subtitle));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Profile',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundImage: AssetImage(
                      'assets/images/girl_portrait.webp',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Riya Singh',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Class 8 • Section A',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            RowCard(
              leading: iconTile(
                Icons.people_outline,
                AppColors.sageDark,
                AppColors.sageSoft,
              ),
              title: 'My Children',
              subtitle: 'Manage linked students',
              onTap: () => _open('My Children', 'Manage linked students'),
            ),
            RowCard(
              leading: iconTile(
                Icons.notifications_outlined,
                AppColors.amber,
                AppColors.amberSoft,
              ),
              title: 'Notifications',
              subtitle: 'Attendance, fees, announcements',
              onTap: () =>
                  _open('Notifications', 'Attendance, fees, announcements'),
            ),
            RowCard(
              leading: iconTile(
                Icons.description_outlined,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Documents',
              subtitle: 'ID card, receipts, certificates',
              onTap: () =>
                  _open('Documents', 'ID card, receipts, certificates'),
            ),
            RowCard(
              leading: iconTile(
                Icons.settings_outlined,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'App Settings',
              subtitle: 'Language, theme, privacy',
              onTap: () => _open('App Settings', 'Language, theme, privacy'),
            ),
            RowCard(
              leading: iconTile(
                Icons.help_outline,
                AppColors.rose,
                AppColors.roseSoft,
              ),
              title: 'Help & Support',
              subtitle: 'Get help or contact school',
              onTap: () =>
                  _open('Help & Support', 'Get help or contact school'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Teacher Portal — the 10 screens from the teacher reference, plus the
/// role selector that is now the app's main screen.
///
/// The parent app above is unchanged apart from the switch-view button on
/// its Home screen. The teacher screens keep the same cream paper
/// background and card language, with a warm brown accent (the reference's
/// buttons and selected tab) instead of the parent's sage green.
/// ---------------------------------------------------------------------------

class TeacherColors {
  static const brown = Color(0xFF8B5E34);
  static const brownDark = Color(0xFF7A4E26);
  static const brownSoft = Color(0xFFF3E8D8);
  static const green = Color(0xFF4C9A52);
  static const greenSoft = Color(0xFFE3F2E4);
}

/// Shared mock data for the teacher screens, so every screen shows the
/// same students, classes, timetable and attendance numbers.
class TeacherData {
  /// Class VIII-A roster, roll order. Riya Mehta is roll 12 and
  /// Aarav Sharma roll 4, matching the earlier mock rows.
  static const List<(int, String)> students = [
    (1, 'Kabir Singh'),
    (2, 'Ananya Patel'),
    (3, 'Vihaan Gupta'),
    (4, 'Aarav Sharma'),
    (5, 'Diya Verma'),
    (6, 'Arjun Nair'),
    (7, 'Ishita Joshi'),
    (8, 'Rohan Khanna'),
    (9, 'Sneha Iyer'),
    (10, 'Aditya Rao'),
    (11, 'Dev Malhotra'),
    (12, 'Riya Mehta'),
    (13, 'Zara Khan'),
    (14, 'Yash Thakur'),
    (15, 'Naina Agarwal'),
    (16, 'Reyansh Bose'),
    (17, 'Tanvi Reddy'),
    (18, 'Ayaan Sheikh'),
    (19, 'Priya Menon'),
    (20, 'Kian Das'),
    (21, 'Anika Choudhury'),
    (22, 'Vivaan Saxena'),
    (23, 'Sara Ali'),
    (24, 'Advik Pillai'),
    (25, 'Meera Nambiar'),
    (26, 'Neil Bhatt'),
    (27, 'Kavya Sinha'),
    (28, 'Arnav Kulkarni'),
    (29, 'Ira Desai'),
    (30, 'Dhruv Mishra'),
    (31, 'Anaya Ghosh'),
    (32, 'Sameer Qureshi'),
    (33, 'Trisha Bhatia'),
    (34, 'Manav Jain'),
    (35, 'Ria Anand'),
    (36, 'Aryan Yadav'),
    (37, 'Kiara Chopra'),
    (38, 'Nikhil Arora'),
    (39, 'Shreya Banerjee'),
    (40, 'Varun Shah'),
    (41, 'Tanya Wadhwa'),
    (42, 'Myra Kapoor'),
  ];

  static const List<({String name, String students, int total})> myClasses = [
    (name: 'Class VIII-A', students: '42 Students', total: 42),
    (name: 'Class VIII-B', students: '40 Students', total: 40),
    (name: 'Class VII-A', students: '38 Students', total: 38),
    (name: 'Class VII-B', students: '37 Students', total: 37),
  ];

  static const List<({String name, String students, int total})> allClasses = [
    ...myClasses,
    (name: 'Class VI-A', students: '36 Students', total: 36),
    (name: 'Class VI-B', students: '35 Students', total: 35),
    (name: 'Class IX-A', students: '44 Students', total: 44),
    (name: 'Class IX-B', students: '41 Students', total: 41),
  ];

  static int totalFor(String klass) {
    for (final c in allClasses) {
      if (c.name == klass) return c.total;
    }
    return 42;
  }

  static int _classIndex(String klass) {
    const order = [
      'Class VIII-A',
      'Class VIII-B',
      'Class VII-A',
      'Class VII-B',
      'Class VI-A',
      'Class VI-B',
      'Class IX-A',
      'Class IX-B',
    ];
    final i = order.indexOf(klass);
    return i < 0 ? 0 : i;
  }

  /// Roster for any class: VIII-A uses the real roster; other classes
  /// rotate the same name pool so every class has its own list.
  static List<({int roll, String name, String attendance})> rosterFor(
    String klass,
  ) {
    final seed = _classIndex(klass);
    final total = totalFor(klass);
    final start = (seed * 7) % students.length;
    return List.generate(total, (i) {
      final entry = students[(start + i) % students.length];
      final attendance = 90 + ((entry.$1 * 13 + seed * 3) % 11);
      return (roll: i + 1, name: entry.$2, attendance: '$attendance%');
    });
  }

  /// Attendance summary for Mon, Nov 24, per class.
  static const Map<
    String,
    ({String percent, String present, String absent, String leave})
  >
  attendanceByClass = {
    'Class VIII-A': (percent: '96%', present: '40', absent: '1', leave: '1'),
    'Class VIII-B': (percent: '95%', present: '38', absent: '1', leave: '1'),
    'Class VII-A': (percent: '97%', present: '37', absent: '1', leave: '0'),
    'Class VII-B': (percent: '94%', present: '35', absent: '2', leave: '0'),
    'Class VI-A': (percent: '95%', present: '34', absent: '1', leave: '1'),
    'Class VI-B': (percent: '93%', present: '33', absent: '1', leave: '1'),
    'Class IX-A': (percent: '96%', present: '42', absent: '1', leave: '1'),
    'Class IX-B': (percent: '95%', present: '39', absent: '1', leave: '1'),
  };

  /// 10-day attendance history per class. The first four rows after
  /// today are what the Attendance screen shows; View All shows all ten.
  static const Map<String, List<(String, String)>> historyByClass = {
    'Class VIII-A': [
      ('Nov 24 (Mon)', '96%'),
      ('Nov 21 (Fri)', '98%'),
      ('Nov 20 (Thu)', '96%'),
      ('Nov 19 (Wed)', '96%'),
      ('Nov 18 (Tue)', '94%'),
      ('Nov 17 (Mon)', '95%'),
      ('Nov 14 (Fri)', '97%'),
      ('Nov 13 (Thu)', '93%'),
      ('Nov 12 (Wed)', '96%'),
      ('Nov 10 (Mon)', '95%'),
    ],
    'Class VIII-B': [
      ('Nov 24 (Mon)', '95%'),
      ('Nov 21 (Fri)', '97%'),
      ('Nov 20 (Thu)', '95%'),
      ('Nov 19 (Wed)', '96%'),
      ('Nov 18 (Tue)', '93%'),
      ('Nov 17 (Mon)', '94%'),
      ('Nov 14 (Fri)', '96%'),
      ('Nov 13 (Thu)', '92%'),
      ('Nov 12 (Wed)', '95%'),
      ('Nov 10 (Mon)', '94%'),
    ],
    'Class VII-A': [
      ('Nov 24 (Mon)', '97%'),
      ('Nov 21 (Fri)', '99%'),
      ('Nov 20 (Thu)', '97%'),
      ('Nov 19 (Wed)', '96%'),
      ('Nov 18 (Tue)', '98%'),
      ('Nov 17 (Mon)', '96%'),
      ('Nov 14 (Fri)', '97%'),
      ('Nov 13 (Thu)', '95%'),
      ('Nov 12 (Wed)', '97%'),
      ('Nov 10 (Mon)', '96%'),
    ],
    'Class VII-B': [
      ('Nov 24 (Mon)', '94%'),
      ('Nov 21 (Fri)', '95%'),
      ('Nov 20 (Thu)', '94%'),
      ('Nov 19 (Wed)', '93%'),
      ('Nov 18 (Tue)', '95%'),
      ('Nov 17 (Mon)', '94%'),
      ('Nov 14 (Fri)', '93%'),
      ('Nov 13 (Thu)', '92%'),
      ('Nov 12 (Wed)', '94%'),
      ('Nov 10 (Mon)', '93%'),
    ],
    'Class VI-A': [
      ('Nov 24 (Mon)', '95%'),
      ('Nov 21 (Fri)', '96%'),
      ('Nov 20 (Thu)', '95%'),
      ('Nov 19 (Wed)', '94%'),
      ('Nov 18 (Tue)', '96%'),
      ('Nov 17 (Mon)', '95%'),
      ('Nov 14 (Fri)', '94%'),
      ('Nov 13 (Thu)', '93%'),
      ('Nov 12 (Wed)', '95%'),
      ('Nov 10 (Mon)', '94%'),
    ],
    'Class VI-B': [
      ('Nov 24 (Mon)', '93%'),
      ('Nov 21 (Fri)', '94%'),
      ('Nov 20 (Thu)', '93%'),
      ('Nov 19 (Wed)', '92%'),
      ('Nov 18 (Tue)', '94%'),
      ('Nov 17 (Mon)', '93%'),
      ('Nov 14 (Fri)', '92%'),
      ('Nov 13 (Thu)', '91%'),
      ('Nov 12 (Wed)', '93%'),
      ('Nov 10 (Mon)', '92%'),
    ],
    'Class IX-A': [
      ('Nov 24 (Mon)', '96%'),
      ('Nov 21 (Fri)', '97%'),
      ('Nov 20 (Thu)', '96%'),
      ('Nov 19 (Wed)', '95%'),
      ('Nov 18 (Tue)', '97%'),
      ('Nov 17 (Mon)', '96%'),
      ('Nov 14 (Fri)', '95%'),
      ('Nov 13 (Thu)', '94%'),
      ('Nov 12 (Wed)', '96%'),
      ('Nov 10 (Mon)', '95%'),
    ],
    'Class IX-B': [
      ('Nov 24 (Mon)', '95%'),
      ('Nov 21 (Fri)', '96%'),
      ('Nov 20 (Thu)', '95%'),
      ('Nov 19 (Wed)', '94%'),
      ('Nov 18 (Tue)', '96%'),
      ('Nov 17 (Mon)', '95%'),
      ('Nov 14 (Fri)', '94%'),
      ('Nov 13 (Thu)', '93%'),
      ('Nov 12 (Wed)', '95%'),
      ('Nov 10 (Mon)', '94%'),
    ],
  };

  /// Attendance summary for a class on a given day. The chip labels are
  /// 'Mon, Nov 24' style; history rows are 'Nov 24 (Mon)' style.
  static ({String percent, String present, String absent, String leave})
  attendanceFor(String klass, String dateLabel) {
    if (klass == 'Class VIII-A' && dateLabel == 'Mon, Nov 24') {
      return (percent: '96%', present: '40', absent: '1', leave: '1');
    }
    final parts = dateLabel.split(', ');
    final historyLabel = parts.length == 2
        ? '${parts[1]} (${parts[0]})'
        : dateLabel;
    final rows = historyByClass[klass] ?? historyByClass['Class VIII-A']!;
    final row = rows.firstWhere(
      (r) => r.$1 == historyLabel,
      orElse: () => rows.first,
    );
    final percent = int.parse(row.$2.replaceAll('%', ''));
    final total = totalFor(klass);
    final present = (total * percent / 100).round();
    return (
      percent: row.$2,
      present: '$present',
      absent: '${total - present}',
      leave: '0',
    );
  }

  /// Full week timetable, Mon 24 – Sat 29, same 5 slots each day.
  static const List<
    List<
      ({
        String time,
        String subject,
        String klass,
        bool isBreak,
        bool highlight,
      })
    >
  >
  weekTimetable = [
    [
      (
        time: '08:30 – 09:15',
        subject: 'Mathematics',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '09:15 – 10:00',
        subject: 'Mathematics',
        klass: 'VIII-B',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '10:00 – 10:20',
        subject: 'Break',
        klass: '',
        isBreak: true,
        highlight: false,
      ),
      (
        time: '10:20 – 11:05',
        subject: 'Mathematics',
        klass: 'VII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '11:05 – 11:50',
        subject: 'Class Meeting',
        klass: 'VIII-A',
        isBreak: false,
        highlight: true,
      ),
    ],
    [
      (
        time: '08:30 – 09:15',
        subject: 'Science',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '09:15 – 10:00',
        subject: 'English',
        klass: 'VIII-B',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '10:00 – 10:20',
        subject: 'Break',
        klass: '',
        isBreak: true,
        highlight: false,
      ),
      (
        time: '10:20 – 11:05',
        subject: 'Science',
        klass: 'VII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '11:05 – 11:50',
        subject: 'English',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
    ],
    [
      (
        time: '08:30 – 09:15',
        subject: 'English',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '09:15 – 10:00',
        subject: 'Mathematics',
        klass: 'VIII-B',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '10:00 – 10:20',
        subject: 'Break',
        klass: '',
        isBreak: true,
        highlight: false,
      ),
      (
        time: '10:20 – 11:05',
        subject: 'Social Science',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '11:05 – 11:50',
        subject: 'Computer',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
    ],
    [
      (
        time: '08:30 – 09:15',
        subject: 'Mathematics',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '09:15 – 10:00',
        subject: 'Science',
        klass: 'VIII-B',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '10:00 – 10:20',
        subject: 'Break',
        klass: '',
        isBreak: true,
        highlight: false,
      ),
      (
        time: '10:20 – 11:05',
        subject: 'English',
        klass: 'VII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '11:05 – 11:50',
        subject: 'Art & Craft',
        klass: 'VIII-B',
        isBreak: false,
        highlight: false,
      ),
    ],
    [
      (
        time: '08:30 – 09:15',
        subject: 'Social Science',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '09:15 – 10:00',
        subject: 'Mathematics',
        klass: 'VII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '10:00 – 10:20',
        subject: 'Break',
        klass: '',
        isBreak: true,
        highlight: false,
      ),
      (
        time: '10:20 – 11:05',
        subject: 'Science',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '11:05 – 11:50',
        subject: 'Physical Education',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
    ],
    [
      (
        time: '08:30 – 09:15',
        subject: 'Mathematics',
        klass: 'VIII-B',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '09:15 – 10:00',
        subject: 'English',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '10:00 – 10:20',
        subject: 'Break',
        klass: '',
        isBreak: true,
        highlight: false,
      ),
      (
        time: '10:20 – 11:05',
        subject: 'Activity Period',
        klass: 'VIII-A',
        isBreak: false,
        highlight: false,
      ),
      (
        time: '11:05 – 11:50',
        subject: 'Class Meeting',
        klass: 'VIII-A',
        isBreak: false,
        highlight: true,
      ),
    ],
  ];

  static IconData subjectIcon(String subject) {
    switch (subject) {
      case 'Mathematics':
        return Icons.calculate_outlined;
      case 'Science':
        return Icons.science_outlined;
      case 'English':
        return Icons.menu_book_outlined;
      case 'Social Science':
        return Icons.public_outlined;
      case 'Computer':
        return Icons.computer_outlined;
      case 'Art & Craft':
        return Icons.palette_outlined;
      case 'Physical Education':
        return Icons.sports_soccer_outlined;
      case 'Class Meeting':
        return Icons.groups_outlined;
      case 'Activity Period':
        return Icons.emoji_events_outlined;
      default:
        return Icons.coffee_outlined;
    }
  }

  /// Unit Test 1 Mathematics score for a roll number. Averages 82
  /// across the 42 rolls, matching the Marks screen.
  static int mathsScore(int roll) => 67 + (roll * 7) % 30;
}

/// The app's main screen: pick Teacher Portal or the Parent view.
/// Either shell is pushed on top, so the system back button — and the
/// swap button on each home screen — returns here to switch views.
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void openTeacher() {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const TeacherShell()));
    }

    void openParent() {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const HomeShell()));
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: sidePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'S',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Simpedu',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        'School ERP',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose your view',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Teacher Portal or Parent — switch anytime.',
                style: TextStyle(fontSize: 15, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              _RoleCard(
                image: 'assets/images/teacher_portrait.jpg',
                title: 'Teacher Portal',
                subtitle: 'Ms. Sharma • Class Teacher, VIII-A\nGreenwood Public School',
                buttonLabel: 'Open Teacher Portal',
                buttonColor: TeacherColors.brown,
                onTap: openTeacher,
              ),
              const SizedBox(height: 16),
              _RoleCard(
                image: 'assets/images/girl_backpack.webp',
                title: 'Parent',
                subtitle: 'Mrs. Singh • Riya Singh\nClass 8 • Section A',
                buttonLabel: 'Open Parent view',
                buttonColor: AppColors.sageDark,
                onTap: openParent,
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Switch views anytime from the top bar.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.buttonColor,
    required this.onTap,
  });

  final String image;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final Color buttonColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Image.asset(
                  image,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  // Keep the top of the art so the teacher's face isn't cut off.
                  alignment: const Alignment(0, -0.8),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          buttonLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Teacher brown button, full width, as in the reference.
Widget teacherButton(String label, VoidCallback onPressed, {IconData? icon}) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: TeacherColors.brown,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

void teacherSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// The teacher 5-tab shell: Home, Classes, Academics, Communication, More.
class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int _index = 0; // 0 home, 1 classes, 2 academics, 3 communication, 4 more

  void _selectTab(int index) => setState(() => _index = index);

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      TeacherHomeScreen(onSelectTab: _selectTab, onPush: _push),
      TeacherClassesScreen(onPush: _push),
      TeacherAcademicsHub(onPush: _push),
      TeacherMessagesScreen(onPush: _push),
      TeacherMoreScreen(onPush: _push),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _selectTab,
        backgroundColor: AppColors.card,
        selectedItemColor: TeacherColors.brown,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'Classes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Academics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Communication',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'More'),
        ],
      ),
    );
  }
}

/// Teacher screen 1 — Teacher Portal home. Greeting, class-teacher chip,
/// 4 stats, 8 quick actions, Today's Classes.
class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({
    super.key,
    required this.onSelectTab,
    required this.onPush,
  });

  final ValueChanged<int> onSelectTab;
  final PushPage onPush;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Teacher Portal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        'Greenwood Public School',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.swap_horiz),
                  color: AppColors.ink,
                  tooltip: 'Switch view',
                ),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () =>
                          onPush(const TeacherAnnouncementsScreen()),
                      icon: const Icon(Icons.notifications_outlined),
                      color: AppColors.ink,
                    ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.rose,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Teacher illustration is the full-width background; greeting and chip sit on top.
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 340,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Portrait zoomed out and shifted right, so the greeting stays clear.
                    Positioned(
                      left: 0,
                      top: -40,
                      width: 480,
                      height: 720,
                      child: Image.asset(
                        'assets/images/teacher_portrait.jpg',
                        fit: BoxFit.fill,
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      top: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good Morning,',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            'Ms. Sharma',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      top: 124,
                      child: _ClassTeacherChip(),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: LiquidGlass(
                        radius: 22,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 6,
                        ),
                        child: const Row(
                          children: [
                            _TeacherStat(
                              icon: Icons.people_outline,
                              color: AppColors.teal,
                              bg: AppColors.tealSoft,
                              value: '42',
                              label: 'Students',
                            ),
                            _TeacherStat(
                              icon: Icons.calendar_month_outlined,
                              color: AppColors.amber,
                              bg: AppColors.amberSoft,
                              value: '3',
                              label: 'Classes',
                            ),
                            _TeacherStat(
                              icon: Icons.check_circle_outline,
                              color: AppColors.blue,
                              bg: AppColors.blueSoft,
                              value: '7',
                              label: 'Pending Tasks',
                            ),
                            _TeacherStat(
                              icon: Icons.mail_outline,
                              color: AppColors.rose,
                              bg: AppColors.roseSoft,
                              value: '2',
                              label: 'Messages',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Quick Actions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onSelectTab(2),
                  child: const Text(
                    'View All >',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 8,
              childAspectRatio: 0.95,
              children: [
                _QuickAction(
                  icon: Icons.calendar_month_outlined,
                  color: AppColors.amber,
                  bg: AppColors.amberSoft,
                  label: 'Timetable',
                  onTap: () => onPush(const TeacherTimetableScreen()),
                ),
                _QuickAction(
                  icon: Icons.check_circle_outline,
                  color: AppColors.teal,
                  bg: AppColors.tealSoft,
                  label: 'Attendance',
                  onTap: () => onPush(const TeacherAttendanceScreen()),
                ),
                _QuickAction(
                  icon: Icons.menu_book_outlined,
                  color: AppColors.blue,
                  bg: AppColors.blueSoft,
                  label: 'Homework',
                  onTap: () => onPush(const TeacherHomeworkScreen()),
                ),
                _QuickAction(
                  icon: Icons.campaign_outlined,
                  color: AppColors.rose,
                  bg: AppColors.roseSoft,
                  label: 'Announcements',
                  onTap: () => onPush(const TeacherAnnouncementsScreen()),
                ),
                _QuickAction(
                  icon: Icons.chat_bubble_outline,
                  color: AppColors.violet,
                  bg: AppColors.violetSoft,
                  label: 'Messages',
                  onTap: () => onSelectTab(3),
                ),
                _QuickAction(
                  icon: Icons.bar_chart_outlined,
                  color: AppColors.amber,
                  bg: AppColors.amberSoft,
                  label: 'Marks',
                  onTap: () => onPush(const TeacherMarksScreen()),
                ),
                _QuickAction(
                  icon: Icons.note_alt_outlined,
                  color: AppColors.teal,
                  bg: AppColors.tealSoft,
                  label: 'Lesson Plans',
                  onTap: () => onPush(const TeacherLessonPlansScreen()),
                ),
                _QuickAction(
                  icon: Icons.folder_outlined,
                  color: AppColors.rose,
                  bg: AppColors.roseSoft,
                  label: 'Study Material',
                  onTap: () => onPush(const TeacherStudyMaterialScreen()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Today's Classes",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onPush(const TeacherTimetableScreen()),
                  child: const Text(
                    'View >',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RowCard(
              leading: iconTile(
                Icons.calculate_outlined,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Mathematics',
              subtitle: '08:30 – 09:15  •  Class VIII-A',
              onTap: () => onPush(const TeacherTimetableScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.calculate_outlined,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'Mathematics',
              subtitle: '09:15 – 10:00  •  Class VIII-B',
              onTap: () => onPush(const TeacherTimetableScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.calculate_outlined,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Mathematics',
              subtitle: '10:20 – 11:05  •  Class VII-A',
              onTap: () => onPush(const TeacherTimetableScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.groups_outlined,
                TeacherColors.brown,
                TeacherColors.brownSoft,
              ),
              title: 'Class Meeting',
              subtitle: '11:05 – 11:50  •  Class VIII-A',
              onTap: () => onPush(const TeacherTimetableScreen()),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ClassTeacherChip extends StatelessWidget {
  const _ClassTeacherChip();

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.school_outlined, size: 18, color: AppColors.ink),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'Class Teacher • VIII-A',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _TeacherStat extends StatelessWidget {
  const _TeacherStat({
    required this.icon,
    required this.color,
    required this.bg,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          iconTile(icon, color, bg, size: 44),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// Teacher screen 2 — Classes. My Classes / All Classes; each class row
/// opens its detail screen.
class TeacherClassesScreen extends StatefulWidget {
  const TeacherClassesScreen({super.key, required this.onPush});

  final PushPage onPush;

  @override
  State<TeacherClassesScreen> createState() => _TeacherClassesScreenState();
}

class _TeacherClassesScreenState extends State<TeacherClassesScreen> {
  String _filter = 'My Classes';

  List<({String name, String students, int total})> get _classes =>
      _filter == 'All Classes' ? TeacherData.allClasses : TeacherData.myClasses;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.menu, color: AppColors.ink),
                const SizedBox(width: 12),
                const Text(
                  'Classes',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _SegmentButton(
                    label: 'My Classes',
                    selected: _filter == 'My Classes',
                    onTap: () => setState(() => _filter = 'My Classes'),
                  ),
                  _SegmentButton(
                    label: 'All Classes',
                    selected: _filter == 'All Classes',
                    onTap: () => setState(() => _filter = 'All Classes'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ..._classes.map(
              (klass) => RowCard(
                leading: iconTile(
                  Icons.people_outline,
                  AppColors.amber,
                  AppColors.amberSoft,
                ),
                title: klass.name,
                subtitle: klass.students,
                onTap: () => widget.onPush(
                  TeacherClassDetailScreen(
                    className: klass.name,
                    students: klass.students,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            teacherButton(
              'Manage Classes',
              () => widget.onPush(
                TeacherManageClassesScreen(onPush: widget.onPush),
              ),
              icon: Icons.add,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Teacher screen 3 — Class detail (Class VIII-A in the reference).
/// Tabs: Overview / Students / Attendance / Marks. The tab contents reuse
/// the same numbers the other teacher screens show, so nothing drifts.
class TeacherClassDetailScreen extends StatefulWidget {
  const TeacherClassDetailScreen({
    super.key,
    required this.className,
    required this.students,
  });

  final String className;
  final String students;

  @override
  State<TeacherClassDetailScreen> createState() =>
      _TeacherClassDetailScreenState();
}

class _TeacherClassDetailScreenState extends State<TeacherClassDetailScreen> {
  String _tab = 'Overview';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.className)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.className,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.students,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/books_stack.webp',
                    width: 120,
                    height: 90,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilterChips(
              options: const ['Overview', 'Students', 'Attendance', 'Marks'],
              selected: _tab,
              onSelected: (value) => setState(() => _tab = value),
            ),
            const SizedBox(height: 20),
            if (_tab == 'Overview') _buildOverview(context),
            if (_tab == 'Students') _buildStudents(context),
            if (_tab == 'Attendance') _buildAttendance(context),
            if (_tab == 'Marks') _buildMarks(context),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.people_outline,
                color: AppColors.teal,
                bg: AppColors.tealSoft,
                value: widget.students.split(' ').first,
                label: 'Total Students',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.check_circle_outline,
                color: TeacherColors.green,
                bg: TeacherColors.greenSoft,
                value:
                    TeacherData.attendanceByClass[widget.className]?.percent ??
                    '—',
                label: 'Avg. Attendance',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          "Today's Activity",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        _ActivityRow(
          icon: Icons.menu_book_outlined,
          color: AppColors.blue,
          bg: AppColors.blueSoft,
          title: 'Mathematics',
          subtitle: '08:30 – 09:15',
          trailing: const _DonePill(label: 'Completed'),
        ),
        _ActivityRow(
          icon: Icons.description_outlined,
          color: AppColors.amber,
          bg: AppColors.amberSoft,
          title: 'Homework',
          subtitle: 'Chapter 5 – Exercises',
          trailing: const _DonePill(label: 'Given'),
        ),
        _ActivityRow(
          icon: Icons.campaign_outlined,
          color: AppColors.rose,
          bg: AppColors.roseSoft,
          title: 'Announcement',
          subtitle: 'Unit Test on Friday',
          trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const TeacherAnnouncementsScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudents(BuildContext context) {
    final roster = TeacherData.rosterFor(widget.className);
    const avatarColors = [
      (AppColors.pink, AppColors.pinkSoft),
      (AppColors.blue, AppColors.blueSoft),
      (AppColors.teal, AppColors.tealSoft),
      (AppColors.amber, AppColors.amberSoft),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...roster.map((student) {
          final colors = avatarColors[student.roll % avatarColors.length];
          return RowCard(
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: colors.$2,
              child: Text(
                student.name[0],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colors.$1,
                ),
              ),
            ),
            title: student.name,
            subtitle:
                'Roll No. ${student.roll} • ${student.attendance} attendance',
            onTap: () {},
          );
        }),
      ],
    );
  }

  Widget _buildAttendance(BuildContext context) {
    final summary = TeacherData.attendanceFor(widget.className, 'Mon, Nov 24');
    return Column(
      children: [
        _AttendanceSummaryCard(
          percent: summary.percent,
          present: summary.present,
          absent: summary.absent,
          leave: summary.leave,
        ),
        const SizedBox(height: 12),
        teacherButton(
          'Mark Attendance',
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TeacherMarkAttendanceScreen(
                className: widget.className,
                dateLabel: 'Mon, Nov 24',
              ),
            ),
          ),
          icon: Icons.check_circle_outline,
        ),
      ],
    );
  }

  Widget _buildMarks(BuildContext context) {
    return Column(
      children: [
        ...TeacherMarksScreen.marks.map(
          (mark) => _MarkRow(subject: mark.$1, percent: mark.$2),
        ),
        const SizedBox(height: 12),
        teacherButton(
          'Enter Marks',
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TeacherMarksScreen()),
          ),
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.bg,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          iconTile(icon, color, bg, size: 44),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _DonePill extends StatelessWidget {
  const _DonePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: TeacherColors.greenSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check, size: 14, color: TeacherColors.green),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: TeacherColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                iconTile(icon, color, bg),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared attendance summary: green 96% ring + Present / Absent / Leave.
class _AttendanceSummaryCard extends StatelessWidget {
  const _AttendanceSummaryCard({
    required this.percent,
    required this.present,
    required this.absent,
    required this.leave,
  });

  final String percent;
  final String present;
  final String absent;
  final String leave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: CircularProgressIndicator(
                    value: 0.96,
                    strokeWidth: 8,
                    backgroundColor: AppColors.sageSoft,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      TeacherColors.green,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      percent,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const Text(
                      'Present',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                _AttendanceCount(
                  icon: Icons.check_circle,
                  color: TeacherColors.green,
                  count: present,
                  label: 'Present',
                ),
                const SizedBox(height: 10),
                _AttendanceCount(
                  icon: Icons.cancel,
                  color: AppColors.rose,
                  count: absent,
                  label: 'Absent',
                ),
                const SizedBox(height: 10),
                _AttendanceCount(
                  icon: Icons.access_time,
                  color: AppColors.amber,
                  count: leave,
                  label: 'Leave',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCount extends StatelessWidget {
  const _AttendanceCount({
    required this.icon,
    required this.color,
    required this.count,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Text(
          count,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// Shared subject-marks row: icon, subject, green percent pill.
class _MarkRow extends StatelessWidget {
  const _MarkRow({required this.subject, required this.percent});

  final String subject;
  final String percent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            iconTile(_markIcon(subject), AppColors.blue, AppColors.blueSoft),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                subject,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: TeacherColors.greenSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                percent,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: TeacherColors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _markIcon(String subject) {
    switch (subject) {
      case 'Mathematics':
        return Icons.calculate_outlined;
      case 'Science':
        return Icons.science_outlined;
      case 'English':
        return Icons.menu_book_outlined;
      case 'Social Science':
        return Icons.public_outlined;
      default:
        return Icons.computer_outlined;
    }
  }
}

/// Teacher screen 4 — Timetable. Week Nov 24 – Nov 30, day chips Mon 24 –
/// Sat 29. Monday's schedule is the reference's; other days have no
/// timetable in this sample.
class TeacherTimetableScreen extends StatefulWidget {
  const TeacherTimetableScreen({super.key});

  @override
  State<TeacherTimetableScreen> createState() => _TeacherTimetableScreenState();
}

class _TeacherTimetableScreenState extends State<TeacherTimetableScreen> {
  static const List<({String day, String date})> _days = [
    (day: 'Mon', date: '24'),
    (day: 'Tue', date: '25'),
    (day: 'Wed', date: '26'),
    (day: 'Thu', date: '27'),
    (day: 'Fri', date: '28'),
    (day: 'Sat', date: '29'),
  ];
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final slots = TeacherData.weekTimetable[_selected];
    return Scaffold(
      appBar: AppBar(title: const Text('Timetable')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.chevron_left, color: AppColors.muted),
                SizedBox(width: 12),
                Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: AppColors.ink,
                ),
                SizedBox(width: 8),
                Text(
                  'Nov 24 – Nov 30',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(width: 12),
                Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_days.length, (index) {
                  final d = _days[index];
                  final selected = index == _selected;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selected = index),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 52,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? TeacherColors.brown
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              d.day,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              d.date,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: selected ? Colors.white : AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            ...slots.map(
              (slot) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: slot.highlight
                        ? TeacherColors.brownSoft
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(
                          slot.time,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      iconTile(
                        TeacherData.subjectIcon(slot.subject),
                        slot.highlight
                            ? TeacherColors.brown
                            : slot.isBreak
                            ? AppColors.amber
                            : AppColors.blue,
                        slot.highlight
                            ? TeacherColors.brownSoft
                            : slot.isBreak
                            ? AppColors.amberSoft
                            : AppColors.blueSoft,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          slot.subject,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (slot.klass.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amberSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            slot.klass,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amber,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Teacher screen 5 — Attendance. Class VIII-A, Mon Nov 24: 96% present,
/// 40 present, 1 absent, 1 leave, plus the 4-day history. The class and
/// date chips open pickers; Mark Attendance opens the roster screen.
class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  String _className = 'Class VIII-A';
  String _dateLabel = 'Mon, Nov 24';

  static const List<String> _dates = [
    'Mon, Nov 24',
    'Fri, Nov 21',
    'Thu, Nov 20',
    'Wed, Nov 19',
    'Tue, Nov 18',
  ];

  Future<void> _pickClass() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final klass in TeacherData.myClasses)
              ListTile(
                title: Text(klass.name),
                trailing: klass.name == _className
                    ? const Icon(Icons.check, color: TeacherColors.brown)
                    : null,
                onTap: () => Navigator.of(context).pop(klass.name),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _className = picked);
  }

  Future<void> _pickDate() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final date in _dates)
              ListTile(
                title: Text(date),
                trailing: date == _dateLabel
                    ? const Icon(Icons.check, color: TeacherColors.brown)
                    : null,
                onTap: () => Navigator.of(context).pop(date),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _dateLabel = picked);
  }

  @override
  Widget build(BuildContext context) {
    final summary = TeacherData.attendanceFor(_className, _dateLabel);
    final history =
        TeacherData.historyByClass[_className] ??
        TeacherData.historyByClass['Class VIII-A']!;
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _DropdownChip(label: _className, onTap: _pickClass),
                  const SizedBox(width: 8),
                  _DropdownChip(label: _dateLabel, onTap: _pickDate),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _AttendanceSummaryCard(
              percent: summary.percent,
              present: summary.present,
              absent: summary.absent,
              leave: summary.leave,
            ),
            const SizedBox(height: 20),
            teacherButton(
              'Mark Attendance',
              () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TeacherMarkAttendanceScreen(
                    className: _className,
                    dateLabel: _dateLabel,
                  ),
                ),
              ),
              icon: Icons.people_outline,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Attendance History',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          TeacherAttendanceHistoryScreen(className: _className),
                    ),
                  ),
                  child: const Text(
                    'View All >',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...history
                .sublist(1, 5)
                .map(
                  (row) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.$1,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          Text(
                            row.$2,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: TeacherColors.green,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DropdownChip extends StatelessWidget {
  const _DropdownChip({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 16),
          ],
        ),
      ),
    );
  }
}

/// Teacher screen 6 — Homework. Assigned / Pending / Completed; the three
/// assignments from the reference, with their due dates.
class TeacherHomeworkScreen extends StatefulWidget {
  const TeacherHomeworkScreen({super.key});

  @override
  State<TeacherHomeworkScreen> createState() => _TeacherHomeworkScreenState();
}

class _TeacherHomeworkScreenState extends State<TeacherHomeworkScreen> {
  String _filter = 'Assigned';

  final List<({String title, String subtitle, String dueLabel})> _assigned = [
    (
      title: 'Chapter 5 – Exercises',
      subtitle: 'Class VIII-A • Mathematics',
      dueLabel: 'Due: Nov 26',
    ),
    (
      title: 'Practice Set – Algebra',
      subtitle: 'Class VIII-B • Mathematics',
      dueLabel: 'Due: Nov 26',
    ),
    (
      title: 'Revision Worksheet',
      subtitle: 'Class VIII-A • Mathematics',
      dueLabel: 'Due: Nov 27',
    ),
  ];

  final List<({String title, String subtitle, String dueLabel})> _completed = [
    (
      title: 'Chapter 4 – Exercises',
      subtitle: 'Class VIII-A • Mathematics',
      dueLabel: 'Submitted Nov 20',
    ),
    (
      title: 'Worksheet – Fractions',
      subtitle: 'Class VIII-B • Mathematics',
      dueLabel: 'Submitted Nov 18',
    ),
  ];

  Future<void> _assignHomework() async {
    final values = await showTeacherFormDialog(
      context,
      title: 'Assign Homework',
      labels: const ['Homework title', 'Class & subject', 'Due date'],
    );
    if (values == null || values[0].isEmpty) return;
    if (!mounted) return;
    setState(() {
      _assigned.add((
        title: values[0],
        subtitle: values[1].isEmpty ? 'Class VIII-A • Mathematics' : values[1],
        dueLabel: 'Due: ${values[2].isEmpty ? 'Nov 28' : values[2]}',
      ));
    });
    teacherSnack(context, 'Homework assigned.');
  }

  @override
  Widget build(BuildContext context) {
    final visible = switch (_filter) {
      'Pending' => _assigned.sublist(1),
      'Completed' => _completed,
      _ => _assigned,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Homework')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _SegmentButton(
                    label: 'Assigned',
                    selected: _filter == 'Assigned',
                    onTap: () => setState(() => _filter = 'Assigned'),
                  ),
                  _SegmentButton(
                    label: 'Pending',
                    selected: _filter == 'Pending',
                    onTap: () => setState(() => _filter = 'Pending'),
                  ),
                  _SegmentButton(
                    label: 'Completed',
                    selected: _filter == 'Completed',
                    onTap: () => setState(() => _filter = 'Completed'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (visible.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'No homework here yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppColors.muted),
                ),
              )
            else
              ...visible.map(
                (hw) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        iconTile(
                          Icons.description_outlined,
                          AppColors.amber,
                          AppColors.amberSoft,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hw.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hw.subtitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hw.dueLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.rose,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            teacherButton('Assign Homework', _assignHomework, icon: Icons.add),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Teacher screen 7 — Marks & Results. Class VIII-A, Unit Test 1, the
/// five subject averages from the reference.
class TeacherMarksScreen extends StatelessWidget {
  const TeacherMarksScreen({super.key});

  /// Shared by the class-detail Marks tab so the numbers never drift.
  static const List<(String, String)> marks = [
    ('Mathematics', '82%'),
    ('Science', '78%'),
    ('English', '88%'),
    ('Social Science', '76%'),
    ('Computer', '92%'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Marks & Results')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _DropdownChip(label: 'Class VIII-A'),
                  SizedBox(width: 8),
                  _DropdownChip(label: 'Unit Test 1'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ...marks.map(
              (mark) => _MarkRow(subject: mark.$1, percent: mark.$2),
            ),
            const SizedBox(height: 8),
            teacherButton(
              'Enter Marks',
              () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const TeacherEnterMarksScreen(className: 'Class VIII-A'),
                ),
              ),
              icon: Icons.edit_outlined,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const TeacherReportScreen(className: 'Class VIII-A'),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TeacherColors.brown,
                  side: const BorderSide(color: TeacherColors.brown),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bar_chart_outlined, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Generate Report',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Teacher screen 8 — Messages. All / Students / Parents / Staff filter;
/// tapping a thread opens the shared chat thread. Compose button floats.
class TeacherMessagesScreen extends StatefulWidget {
  const TeacherMessagesScreen({super.key, required this.onPush});

  final PushPage onPush;

  @override
  State<TeacherMessagesScreen> createState() => _TeacherMessagesScreenState();
}

class _TeacherMessagesScreenState extends State<TeacherMessagesScreen> {
  String _filter = 'All';

  final List<
    ({
      String name,
      String preview,
      String time,
      String group,
      Color color,
      Color bg,
      int unread,
    })
  >
  _threads = [
    (
      name: 'Class VIII-A (42)',
      preview: 'Homework reminder for Chapter 5 …',
      time: '10:24 AM',
      group: 'Students',
      color: AppColors.amber,
      bg: AppColors.amberSoft,
      unread: 3,
    ),
    (
      name: 'Riya Mehta',
      preview: 'Ma’am, can I submit the assignmen…',
      time: 'Yesterday',
      group: 'Students',
      color: AppColors.pink,
      bg: AppColors.pinkSoft,
      unread: 0,
    ),
    (
      name: 'Parent – Aarav S.',
      preview: 'Thank you for the update.',
      time: 'Nov 22',
      group: 'Parents',
      color: AppColors.teal,
      bg: AppColors.tealSoft,
      unread: 0,
    ),
    (
      name: 'Teaching Staff',
      preview: 'Staff meeting at 4 PM today.',
      time: 'Nov 22',
      group: 'Staff',
      color: AppColors.blue,
      bg: AppColors.blueSoft,
      unread: 0,
    ),
  ];

  Future<void> _compose() async {
    final created = await Navigator.of(context)
        .push<({String name, String preview})>(
          MaterialPageRoute<({String name, String preview})>(
            builder: (_) => const TeacherComposeMessageScreen(),
          ),
        );
    if (created == null || !mounted) return;
    setState(() {
      _threads.insert(0, (
        name: created.name,
        preview: created.preview,
        time: 'Now',
        group: 'Students',
        color: AppColors.pink,
        bg: AppColors.pinkSoft,
        unread: 0,
      ));
    });
    teacherSnack(context, 'Message sent.');
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filter == 'All'
        ? _threads
        : _threads.where((t) => t.group == _filter).toList();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _compose,
        backgroundColor: TeacherColors.brown,
        child: const Icon(Icons.edit_outlined, color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: sidePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.arrow_back, color: AppColors.ink),
                  const SizedBox(width: 12),
                  const Text(
                    'Messages',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilterChips(
                options: const ['All', 'Students', 'Parents', 'Staff'],
                selected: _filter,
                onSelected: (value) => setState(() => _filter = value),
              ),
              const SizedBox(height: 20),
              ...visible.map(
                (thread) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => widget.onPush(
                        ChatThreadScreen(
                          name: thread.name,
                          preview: thread.preview,
                          time: thread.time,
                          color: thread.color,
                          bg: thread.bg,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: thread.bg,
                              child: Text(
                                thread.name[0],
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: thread.color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    thread.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    thread.preview,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  thread.time,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (thread.unread > 0)
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: const BoxDecoration(
                                      color: AppColors.rose,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${thread.unread}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Teacher screen 9 — Announcements. Published / Drafts; the three
/// published notices from the reference.
class TeacherAnnouncementsScreen extends StatefulWidget {
  const TeacherAnnouncementsScreen({super.key});

  @override
  State<TeacherAnnouncementsScreen> createState() =>
      _TeacherAnnouncementsScreenState();
}

class _TeacherAnnouncementsScreenState
    extends State<TeacherAnnouncementsScreen> {
  String _filter = 'Published';

  final List<
    ({
      String title,
      String body,
      String time,
      IconData icon,
      Color color,
      Color bg,
    })
  >
  _published = [
    (
      title: 'Unit Test on Friday',
      body: 'For classes VIII-A and VIII-B',
      time: 'Nov 22, 10:30 AM',
      icon: Icons.campaign_outlined,
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
    (
      title: 'Science Exhibition',
      body: 'Registrations open till 20 Dec',
      time: 'Nov 20, 02:15 PM',
      icon: Icons.calendar_month_outlined,
      color: AppColors.blue,
      bg: AppColors.blueSoft,
    ),
    (
      title: 'PTM – 30 Nov',
      body: 'Parent Teacher Meeting for all classes',
      time: 'Nov 18, 09:00 AM',
      icon: Icons.people_outline,
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
  ];

  final List<({String title, String body, String saved})> _drafts = [
    (
      title: 'PTM Reminder',
      body: 'Send a reminder for the PTM on 30 Nov',
      saved: 'Draft saved Nov 23',
    ),
    (
      title: 'Winter Uniform Notice',
      body: 'Uniform changes from 1 Dec',
      saved: 'Draft saved Nov 21',
    ),
  ];

  Future<void> _newAnnouncement() async {
    final created = await Navigator.of(context)
        .push<({String title, String body})>(
          MaterialPageRoute<({String title, String body})>(
            builder: (_) => const TeacherNewAnnouncementScreen(),
          ),
        );
    if (created == null) return;
    if (!mounted) return;
    setState(() {
      _published.insert(0, (
        title: created.title,
        body: created.body,
        time: 'Now',
        icon: Icons.campaign_outlined,
        color: AppColors.amber,
        bg: AppColors.amberSoft,
      ));
    });
    teacherSnack(context, 'Announcement published.');
  }

  void _publishDraft(int index) {
    final draft = _drafts[index];
    setState(() {
      _drafts.removeAt(index);
      _published.insert(0, (
        title: draft.title,
        body: draft.body,
        time: 'Now',
        icon: Icons.campaign_outlined,
        color: AppColors.amber,
        bg: AppColors.amberSoft,
      ));
    });
    teacherSnack(context, 'Announcement published.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _SegmentButton(
                    label: 'Published',
                    selected: _filter == 'Published',
                    onTap: () => setState(() => _filter = 'Published'),
                  ),
                  _SegmentButton(
                    label: 'Drafts',
                    selected: _filter == 'Drafts',
                    onTap: () => setState(() => _filter = 'Drafts'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_filter == 'Drafts')
              ..._drafts.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconTile(
                          Icons.description_outlined,
                          AppColors.amber,
                          AppColors.amberSoft,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.value.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.value.body,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.value.saved,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _publishDraft(entry.key),
                          child: const Text(
                            'Publish',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: TeacherColors.brown,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ..._published.map(
                (notice) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconTile(notice.icon, notice.color, notice.bg),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notice.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                notice.body,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                notice.time,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.more_horiz, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            teacherButton(
              'New Announcement',
              _newAnnouncement,
              icon: Icons.add,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Teacher screen 10 — More. The six rows from the reference, plus a
/// Switch to Parent view row at the bottom.
class TeacherMoreScreen extends StatelessWidget {
  const TeacherMoreScreen({super.key, required this.onPush});

  final PushPage onPush;

  void _open(String title, String subtitle) {
    onPush(SimpleDetailScreen(title: title, subtitle: subtitle));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.arrow_back, color: AppColors.ink),
                const SizedBox(width: 12),
                const Text(
                  'More',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/teacher_portrait.jpg',
                height: 300,
                width: double.infinity,
                fit: BoxFit.cover,
                // Portrait art: taller frame, anchored so the face and books are both in view.
                alignment: const Alignment(0, -0.5),
              ),
            ),
            const SizedBox(height: 20),
            RowCard(
              leading: iconTile(
                Icons.note_alt_outlined,
                AppColors.amber,
                AppColors.amberSoft,
              ),
              title: 'Lesson Plans',
              subtitle: 'Weekly lesson plans for your classes',
              onTap: () => onPush(const TeacherLessonPlansScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.folder_outlined,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Study Material',
              subtitle: 'Notes, resources and PDFs for your classes',
              onTap: () => onPush(const TeacherStudyMaterialScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.event_note_outlined,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'Leave & Requests',
              subtitle: 'Apply for leave, view requests',
              onTap: () =>
                  _open('Leave & Requests', 'Apply for leave, view requests'),
            ),
            RowCard(
              leading: iconTile(
                Icons.calendar_month_outlined,
                AppColors.rose,
                AppColors.roseSoft,
              ),
              title: 'Calendar',
              subtitle: 'School calendar & events',
              onTap: () => _open('Calendar', 'School calendar & events'),
            ),
            RowCard(
              leading: iconTile(
                Icons.bar_chart_outlined,
                AppColors.violet,
                AppColors.violetSoft,
              ),
              title: 'Reports',
              subtitle: 'Class & student reports',
              onTap: () =>
                  onPush(const TeacherReportScreen(className: 'Class VIII-A')),
            ),
            RowCard(
              leading: iconTile(
                Icons.settings_outlined,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'Settings',
              subtitle: 'App settings & preferences',
              onTap: () => _open('Settings', 'App settings & preferences'),
            ),
            RowCard(
              leading: iconTile(
                Icons.swap_horiz,
                TeacherColors.brown,
                TeacherColors.brownSoft,
              ),
              title: 'Switch to Parent view',
              subtitle: 'Open the parent screens instead',
              onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// The teacher Academics tab: a hub listing Timetable, Attendance,
/// Homework and Marks & Results — the four screens the reference shows
/// with the Academics tab selected.
class TeacherAcademicsHub extends StatelessWidget {
  const TeacherAcademicsHub({super.key, required this.onPush});

  final PushPage onPush;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Academics',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ms. Sharma • Class VIII-A',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            heroImage('assets/images/books_stack.webp', 140),
            const SizedBox(height: 20),
            RowCard(
              leading: iconTile(
                Icons.calendar_month_outlined,
                AppColors.amber,
                AppColors.amberSoft,
              ),
              title: 'Timetable',
              subtitle: 'Weekly class schedule',
              onTap: () => onPush(const TeacherTimetableScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.check_circle_outline,
                AppColors.teal,
                AppColors.tealSoft,
              ),
              title: 'Attendance',
              subtitle: 'Mark & review attendance',
              onTap: () => onPush(const TeacherAttendanceScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.menu_book_outlined,
                AppColors.blue,
                AppColors.blueSoft,
              ),
              title: 'Homework',
              subtitle: 'Assign & track homework',
              onTap: () => onPush(const TeacherHomeworkScreen()),
            ),
            RowCard(
              leading: iconTile(
                Icons.bar_chart_outlined,
                AppColors.rose,
                AppColors.roseSoft,
              ),
              title: 'Marks & Results',
              subtitle: 'Enter marks & generate reports',
              onTap: () => onPush(const TeacherMarksScreen()),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Shows a small form dialog with labeled text fields and returns the
/// entered values when Save is tapped, or null on Cancel.
Future<List<String>?> showTeacherFormDialog(
  BuildContext context, {
  required String title,
  required List<String> labels,
}) async {
  final controllers = [for (final _ in labels) TextEditingController()];
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[i],
                decoration: InputDecoration(
                  labelText: labels[i],
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Save'),
        ),
      ],
    ),
  );
  if (saved != true) return null;
  return [for (final c in controllers) c.text.trim()];
}

/// Mark Attendance — the full roster for a class and day, with a
/// Present / Absent / Leave toggle per student and a save button.
class TeacherMarkAttendanceScreen extends StatefulWidget {
  const TeacherMarkAttendanceScreen({
    super.key,
    required this.className,
    required this.dateLabel,
  });

  final String className;
  final String dateLabel;

  @override
  State<TeacherMarkAttendanceScreen> createState() =>
      _TeacherMarkAttendanceScreenState();
}

class _TeacherMarkAttendanceScreenState
    extends State<TeacherMarkAttendanceScreen> {
  late final Map<int, String> _status;

  @override
  void initState() {
    super.initState();
    final summary = TeacherData.attendanceFor(
      widget.className,
      widget.dateLabel,
    );
    final absent = int.tryParse(summary.absent) ?? 0;
    final leave = int.tryParse(summary.leave) ?? 0;
    _status = {
      for (final s in TeacherData.rosterFor(widget.className))
        s.roll: 'Present',
    };
    // Mock absent / leave picks, so the saved counts match the summary.
    const absentRolls = [15, 7, 21];
    const leaveRolls = [23, 9, 31];
    for (var i = 0; i < absent && i < absentRolls.length; i++) {
      if (_status.containsKey(absentRolls[i])) {
        _status[absentRolls[i]] = 'Absent';
      }
    }
    for (var i = 0; i < leave && i < leaveRolls.length; i++) {
      if (_status.containsKey(leaveRolls[i])) {
        _status[leaveRolls[i]] = 'Leave';
      }
    }
  }

  int _count(String status) => _status.values.where((s) => s == status).length;

  @override
  Widget build(BuildContext context) {
    final roster = TeacherData.rosterFor(widget.className);
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              '${widget.className} • ${widget.dateLabel}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Present ${_count('Present')} • Absent ${_count('Absent')} • Leave ${_count('Leave')}',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            ...roster.map(
              (student) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.tealSoft,
                            child: Text(
                              student.name[0],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.teal,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  'Roll No. ${student.roll}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _StatusChip(
                            label: 'Present',
                            selected: _status[student.roll] == 'Present',
                            color: TeacherColors.green,
                            onTap: () => setState(
                              () => _status[student.roll] = 'Present',
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusChip(
                            label: 'Absent',
                            selected: _status[student.roll] == 'Absent',
                            color: AppColors.rose,
                            onTap: () => setState(
                              () => _status[student.roll] = 'Absent',
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusChip(
                            label: 'Leave',
                            selected: _status[student.roll] == 'Leave',
                            color: AppColors.amber,
                            onTap: () =>
                                setState(() => _status[student.roll] = 'Leave'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            teacherButton('Save Attendance', () {
              teacherSnack(
                context,
                'Attendance saved — ${_count('Present')} present, ${_count('Absent')} absent, ${_count('Leave')} leave.',
              );
              Navigator.of(context).pop();
            }, icon: Icons.check_circle_outline),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : AppColors.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

/// Full 10-day attendance history for one class, from the
/// Attendance screen's "View All" link.
class TeacherAttendanceHistoryScreen extends StatelessWidget {
  const TeacherAttendanceHistoryScreen({super.key, required this.className});

  final String className;

  @override
  Widget build(BuildContext context) {
    final history =
        TeacherData.historyByClass[className] ??
        TeacherData.historyByClass['Class VIII-A']!;
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              '$className • Last 10 school days',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            ...history.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.$1,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        row.$2,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: TeacherColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Enter Marks — Unit Test 1 Mathematics scores for the whole roster,
/// with steppers per student and a live class average.
class TeacherEnterMarksScreen extends StatefulWidget {
  const TeacherEnterMarksScreen({super.key, required this.className});

  final String className;

  @override
  State<TeacherEnterMarksScreen> createState() =>
      _TeacherEnterMarksScreenState();
}

class _TeacherEnterMarksScreenState extends State<TeacherEnterMarksScreen> {
  late final Map<int, int> _scores;

  @override
  void initState() {
    super.initState();
    _scores = {
      for (final s in TeacherData.rosterFor(widget.className))
        s.roll: TeacherData.mathsScore(s.roll),
    };
  }

  int get _average {
    if (_scores.isEmpty) return 0;
    final sum = _scores.values.reduce((a, b) => a + b);
    return (sum / _scores.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final roster = TeacherData.rosterFor(widget.className);
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Marks')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unit Test 1 • Mathematics',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.className} • ${roster.length} students • Class average: $_average%',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...roster.map(
              (student) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.blueSoft,
                        child: Text(
                          student.name[0],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              'Roll No. ${student.roll}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() {
                          final score = _scores[student.roll] ?? 0;
                          if (score > 0) {
                            _scores[student.roll] = score - 1;
                          }
                        }),
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.muted,
                      ),
                      SizedBox(
                        width: 36,
                        child: Text(
                          '${_scores[student.roll] ?? 0}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() {
                          final score = _scores[student.roll] ?? 0;
                          if (score < 100) {
                            _scores[student.roll] = score + 1;
                          }
                        }),
                        icon: const Icon(Icons.add_circle_outline),
                        color: TeacherColors.brown,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            teacherButton('Save Marks', () {
              teacherSnack(
                context,
                'Marks saved for ${roster.length} students.',
              );
              Navigator.of(context).pop();
            }, icon: Icons.check_circle_outline),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Class Report — Unit Test 1 summary: overall average, highest and
/// lowest subjects, subject bars, grade distribution and the topper.
class TeacherReportScreen extends StatelessWidget {
  const TeacherReportScreen({super.key, required this.className});

  final String className;

  @override
  Widget build(BuildContext context) {
    final marks = TeacherMarksScreen.marks;
    int valueOf((String, String) mark) =>
        int.parse(mark.$2.replaceAll('%', ''));
    final average = (marks.map(valueOf).reduce((a, b) => a + b) / marks.length)
        .round();
    final highest = marks.reduce((a, b) => valueOf(a) >= valueOf(b) ? a : b);
    final lowest = marks.reduce((a, b) => valueOf(a) <= valueOf(b) ? a : b);
    return Scaffold(
      appBar: AppBar(title: const Text('Class Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Unit Test 1 • $className',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.bar_chart_outlined,
                    color: AppColors.blue,
                    bg: AppColors.blueSoft,
                    value: '$average%',
                    label: 'Overall Average',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.emoji_events_outlined,
                    color: TeacherColors.green,
                    bg: TeacherColors.greenSoft,
                    value: highest.$2,
                    label: 'Highest • ${highest.$1}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.trending_down_outlined,
                    color: AppColors.rose,
                    bg: AppColors.roseSoft,
                    value: lowest.$2,
                    label: 'Lowest • ${lowest.$1}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Subject averages',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            ...marks.map(
              (mark) => _ReportBarRow(
                label: mark.$1,
                value: mark.$2,
                fraction: valueOf(mark) / 100,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Grade distribution',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            ...const [
              ('A • 90 and above', '10 students', 10 / 42),
              ('B • 80 – 89', '14 students', 14 / 42),
              ('C • 70 – 79', '14 students', 14 / 42),
              ('D • 60 – 69', '4 students', 4 / 42),
            ].map(
              (grade) => _ReportBarRow(
                label: grade.$1,
                value: grade.$2,
                fraction: grade.$3,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: TeacherColors.brownSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Topper — Tanvi Reddy, 96% in Mathematics',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Pass rate 100% — all 42 students passed.',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ReportBarRow extends StatelessWidget {
  const _ReportBarRow({
    required this.label,
    required this.value,
    required this.fraction,
  });

  final String label;
  final String value;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: TeacherColors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 8,
                color: AppColors.line,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: fraction,
                    child: Container(height: 8, color: TeacherColors.green),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lesson Plans — weekly plans with a status per plan, plus Add.
class TeacherLessonPlansScreen extends StatefulWidget {
  const TeacherLessonPlansScreen({super.key});

  @override
  State<TeacherLessonPlansScreen> createState() =>
      _TeacherLessonPlansScreenState();
}

class _TeacherLessonPlansScreenState extends State<TeacherLessonPlansScreen> {
  final List<({String title, String subject, String status})> _week1 = [
    (
      title: 'Algebra – Linear Equations',
      subject: 'Mathematics • VIII-A',
      status: 'Completed',
    ),
    (
      title: 'Light – Reflection',
      subject: 'Science • VIII-A',
      status: 'In progress',
    ),
    (
      title: 'Tenses – Revision',
      subject: 'English • VIII-A',
      status: 'Planned',
    ),
  ];

  final List<({String title, String subject, String status})> _week2 = [
    (
      title: 'Quadratic Equations',
      subject: 'Mathematics • VIII-A',
      status: 'Planned',
    ),
    (
      title: 'Electricity – Basics',
      subject: 'Science • VIII-B',
      status: 'Planned',
    ),
    (title: 'Letter Writing', subject: 'English • VIII-A', status: 'Planned'),
  ];

  Future<void> _addPlan() async {
    final values = await showTeacherFormDialog(
      context,
      title: 'Add Lesson Plan',
      labels: const ['Lesson title', 'Subject & class'],
    );
    if (values == null || values[0].isEmpty) return;
    if (!mounted) return;
    setState(() {
      _week2.add((
        title: values[0],
        subject: values[1].isEmpty ? 'Mathematics • VIII-A' : values[1],
        status: 'Planned',
      ));
    });
    teacherSnack(context, 'Lesson plan added.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson Plans')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _weekSection('Week 1 • Nov 24 – 28', _week1),
            _weekSection('Week 2 • Dec 1 – 5', _week2),
            const SizedBox(height: 8),
            teacherButton('Add Lesson Plan', _addPlan, icon: Icons.add),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _weekSection(
    String heading,
    List<({String title, String subject, String status})> plans,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        ...plans.map(
          (plan) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  iconTile(
                    TeacherData.subjectIcon(plan.subject.split(' • ').first),
                    AppColors.blue,
                    AppColors.blueSoft,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plan.subject,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PlanStatusPill(status: plan.status),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _PlanStatusPill extends StatelessWidget {
  const _PlanStatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (Color, Color) colors = switch (status) {
      'Completed' => (TeacherColors.green, TeacherColors.greenSoft),
      'In progress' => (AppColors.amber, AppColors.amberSoft),
      _ => (AppColors.muted, AppColors.paper),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.$2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: colors.$1,
        ),
      ),
    );
  }
}

/// Study Material — files grouped by subject; tapping one opens its
/// detail page.
class TeacherStudyMaterialScreen extends StatelessWidget {
  const TeacherStudyMaterialScreen({super.key});

  static const List<(String, List<(String, String)>)> _sections = [
    (
      'Mathematics',
      [
        ('Algebra notes (PDF)', '2.1 MB • Nov 20'),
        ('Practice worksheet 5 (PDF)', '0.8 MB • Nov 22'),
      ],
    ),
    (
      'Science',
      [
        ('Light chapter slides (PPT)', '4.8 MB • Nov 19'),
        ('Lab safety notes (PDF)', '1.2 MB • Nov 18'),
      ],
    ),
    ('English', [('Grammar worksheet (PDF)', '0.6 MB • Nov 21')]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Material')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            for (final section in _sections) ...[
              Text(
                section.$1,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              for (final file in section.$2)
                RowCard(
                  leading: iconTile(
                    Icons.description_outlined,
                    AppColors.blue,
                    AppColors.blueSoft,
                  ),
                  title: file.$1,
                  subtitle: file.$2,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SimpleDetailScreen(
                        title: file.$1,
                        subtitle: 'Study material for Class VIII-A',
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Manage Classes — the teacher's classes with an Add Class form.
class TeacherManageClassesScreen extends StatefulWidget {
  const TeacherManageClassesScreen({super.key, required this.onPush});

  final PushPage onPush;

  @override
  State<TeacherManageClassesScreen> createState() =>
      _TeacherManageClassesScreenState();
}

class _TeacherManageClassesScreenState
    extends State<TeacherManageClassesScreen> {
  final List<({String name, String students, int total})> _classes = [
    ...TeacherData.myClasses,
  ];

  Future<void> _addClass() async {
    final values = await showTeacherFormDialog(
      context,
      title: 'Add Class',
      labels: const ['Class name', 'Students'],
    );
    if (values == null || values[0].isEmpty) return;
    if (!mounted) return;
    final count = int.tryParse(values[1]) ?? 30;
    setState(() {
      _classes.add((
        name: values[0],
        students: '$count Students',
        total: count,
      ));
    });
    teacherSnack(context, 'Class added.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Classes')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            ..._classes.map(
              (klass) => RowCard(
                leading: iconTile(
                  Icons.people_outline,
                  AppColors.amber,
                  AppColors.amberSoft,
                ),
                title: klass.name,
                subtitle: klass.students,
                onTap: () => widget.onPush(
                  TeacherClassDetailScreen(
                    className: klass.name,
                    students: klass.students,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            teacherButton('Add Class', _addClass, icon: Icons.add),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Compose a message — returns the new thread to the Messages screen.
class TeacherComposeMessageScreen extends StatefulWidget {
  const TeacherComposeMessageScreen({super.key});

  @override
  State<TeacherComposeMessageScreen> createState() =>
      _TeacherComposeMessageScreenState();
}

class _TeacherComposeMessageScreenState
    extends State<TeacherComposeMessageScreen> {
  final _toController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _toController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Message')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            TextField(
              controller: _toController,
              decoration: const InputDecoration(
                labelText: 'To',
                hintText: 'Name or group',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            teacherButton('Send', () {
              final message = _messageController.text.trim();
              if (message.isEmpty) {
                teacherSnack(context, 'Write a message first.');
                return;
              }
              final to = _toController.text.trim();
              Navigator.of(
                context,
              ).pop((name: to.isEmpty ? 'Riya Mehta' : to, preview: message));
            }, icon: Icons.send_outlined),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// New Announcement — returns the announcement to the Announcements
/// screen, which publishes it.
class TeacherNewAnnouncementScreen extends StatefulWidget {
  const TeacherNewAnnouncementScreen({super.key});

  @override
  State<TeacherNewAnnouncementScreen> createState() =>
      _TeacherNewAnnouncementScreenState();
}

class _TeacherNewAnnouncementScreenState
    extends State<TeacherNewAnnouncementScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Announcement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Announcement title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            teacherButton('Publish', () {
              final title = _titleController.text.trim();
              if (title.isEmpty) {
                teacherSnack(context, 'Add a title first.');
                return;
              }
              final body = _bodyController.text.trim();
              Navigator.of(context).pop((
                title: title,
                body: body.isEmpty ? 'Announcement for all classes' : body,
              ));
            }, icon: Icons.campaign_outlined),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
