// Shared tokens, widgets and mock data for School_App_UI.
//
// Extracted from lib/main.dart so the new screen files under
// lib/screens/ can use them without importing main.dart
// (which would be a circular import).
import 'package:flutter/material.dart';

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

const double sidePadding = 20;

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

