// Teacher More extras: T-10 Profile, Leave & Requests, Calendar,
// Settings, and the study-material file detail screen.
//
// T-10 follows docs/spec-teacher.md §5 (Figma frame T-10, Ms. Sharma
// persona). Leave, Calendar and Settings replace the generic
// SimpleDetailScreen rows previously opened from TeacherMoreScreen.
import 'package:flutter/material.dart';

import '../shared.dart';

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Brown full-width button, matching the teacherButton pattern in
/// lib/main.dart (which cannot be imported here).
Widget _brownButton(String label, VoidCallback onPressed, {IconData? icon}) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: TeacherColors.brown,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

Widget _sectionTitle(String title) {
  return Text(
    title,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
    ),
  );
}

// ---------------------------------------------------------------------------
// T-10 — Teacher Profile
// ---------------------------------------------------------------------------

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will need your phone number and password to sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sign out',
              style: TextStyle(color: Color(0xFFD92D20)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) onSignOut();
  }

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 16, color: AppColors.ink),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar title: the gradient hero is the first thing seen
      // (spec §5.1). The AppBar still supplies the back button.
      appBar: AppBar(title: const Text('')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              decoration: BoxDecoration(
                // Figma gradient kept verbatim (spec §1.1).
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    child: const Text(
                      'MS',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ms. Sharma',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Class Teacher · VIII-A',
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Greenwood High',
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow('Name', 'Ms. Sharma'),
                  const SizedBox(height: 12),
                  _detailRow('Phone', '+91 98765 43210'),
                  const SizedBox(height: 12),
                  // Email row omitted: no Sharma email exists in any
                  // source (spec §2 point 1). Do not invent one.
                  //
                  // Subjects row keeps the Figma value ("Mathematics,
                  // Science") — unconfirmed for the Ms. Sharma persona
                  // (spec §2 point 1, open decision).
                  _detailRow('Subjects', 'Mathematics, Science'),
                  const SizedBox(height: 12),
                  _detailRow('Classes', 'VIII-A, VIII-B, VII-A, VII-B'),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _confirmSignOut(context),
                style: ElevatedButton.styleFrom(
                  // Figma error solid kept verbatim (spec §1.1).
                  backgroundColor: const Color(0xFFD92D20),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Sign out',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

// ---------------------------------------------------------------------------
// Leave & Requests
// ---------------------------------------------------------------------------

class _LeaveRequest {
  _LeaveRequest({
    required this.dateLine,
    required this.reason,
    required this.status,
  });

  final String dateLine;
  final String reason;
  final String status; // 'Approved' or 'Pending'
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _fmtDate(DateTime date) =>
    '${date.day} ${_monthNames[date.month - 1]} ${date.year}';

class TeacherLeaveScreen extends StatefulWidget {
  const TeacherLeaveScreen({super.key});

  @override
  State<TeacherLeaveScreen> createState() => _TeacherLeaveScreenState();
}

class _TeacherLeaveScreenState extends State<TeacherLeaveScreen> {
  final List<_LeaveRequest> _requests = [
    _LeaveRequest(
      dateLine: '14 Nov 2026',
      reason: 'Personal',
      status: 'Approved',
    ),
    _LeaveRequest(dateLine: '28 Oct 2026', reason: 'Sick', status: 'Approved'),
  ];

  DateTime? _from;
  DateTime? _to;
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2026, 11, 24),
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2027, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        _fromController.text = _fmtDate(picked);
      } else {
        _to = picked;
        _toController.text = _fmtDate(picked);
      }
    });
  }

  void _submit() {
    final reason = _reasonController.text.trim();
    if (_from == null || _to == null || reason.isEmpty) {
      _snack(context, 'Fill in the dates and a reason.');
      return;
    }
    final dateLine = _from == _to
        ? _fmtDate(_from!)
        : '${_fmtDate(_from!)} – ${_fmtDate(_to!)}';
    setState(() {
      _requests.insert(
        0,
        _LeaveRequest(dateLine: dateLine, reason: reason, status: 'Pending'),
      );
      _from = null;
      _to = null;
      _fromController.clear();
      _toController.clear();
      _reasonController.clear();
    });
    _snack(context, 'Leave request submitted.');
  }

  Widget _requestRow(_LeaveRequest request) {
    final isApproved = request.status == 'Approved';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.dateLine,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    request.reason,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            _pill(
              request.status,
              isApproved ? TeacherColors.greenSoft : AppColors.amberSoft,
              isApproved ? TeacherColors.green : AppColors.amber,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _dateField({
    required Key key,
    required String label,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return TextField(
      key: key,
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Select date',
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave & Requests')),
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
                color: TeacherColors.brownSoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Leave balance',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TeacherColors.brown,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '12 days left',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: TeacherColors.brown,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Annual leave balance',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('My requests'),
            const SizedBox(height: 12),
            for (final request in _requests) _requestRow(request),
            const SizedBox(height: 8),
            _sectionTitle('Apply for leave'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  _dateField(
                    key: const Key('leaveFrom'),
                    label: 'From',
                    controller: _fromController,
                    onTap: () => _pickDate(true),
                  ),
                  const SizedBox(height: 12),
                  _dateField(
                    key: const Key('leaveTo'),
                    label: 'To',
                    controller: _toController,
                    onTap: () => _pickDate(false),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('leaveReason'),
                    controller: _reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Reason',
                      hintText: 'Reason for leave',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _brownButton('Submit request', _submit),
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

// ---------------------------------------------------------------------------
// Calendar
// ---------------------------------------------------------------------------

class _CalendarEvent {
  const _CalendarEvent({
    required this.title,
    required this.dateLine,
    required this.day,
    required this.detail,
  });

  final String title;
  final String dateLine;
  final int day;
  final String detail;
}

/// November 2026 events. Weekdays follow the app's own convention
/// (TeacherData: Mon, Nov 24) rather than the real calendar, so the
/// screen agrees with the rest of the app.
const List<_CalendarEvent> _novemberEvents = [
  _CalendarEvent(
    title: 'PTM',
    dateLine: 'Sun, 30 Nov 2026',
    day: 30,
    detail: 'Parent-teacher meeting for all classes.',
  ),
  _CalendarEvent(
    title: 'Science Exhibition',
    dateLine: 'Fri, 28 Nov 2026',
    day: 28,
    detail: 'School science exhibition, all classes.',
  ),
  _CalendarEvent(
    title: 'Unit Test',
    dateLine: 'Fri, 21 Nov 2026',
    day: 21,
    detail: 'Unit Test 1 for Class VIII-A.',
  ),
  _CalendarEvent(
    title: 'Diwali break',
    dateLine: 'Thu, 20 Nov – Sun, 23 Nov 2026',
    day: 20,
    detail: 'School closed for the Diwali break.',
  ),
];

class TeacherCalendarScreen extends StatefulWidget {
  const TeacherCalendarScreen({super.key});

  @override
  State<TeacherCalendarScreen> createState() => _TeacherCalendarScreenState();
}

class _TeacherCalendarScreenState extends State<TeacherCalendarScreen> {
  int _expandedIndex = -1;

  Widget _eventRow(_CalendarEvent event, int index) {
    final expanded = _expandedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => setState(
            () => _expandedIndex = expanded ? -1 : index,
          ),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: TeacherColors.brownSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${event.day}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: TeacherColors.brown,
                            ),
                          ),
                          const Text(
                            'Nov',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            event.dateLine,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      expanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                      color: AppColors.muted,
                    ),
                  ],
                ),
                if (expanded) ...[
                  const SizedBox(height: 12),
                  Text(
                    event.detail,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _sectionTitle('November 2026'),
            const SizedBox(height: 12),
            for (var i = 0; i < _novemberEvents.length; i++)
              _eventRow(_novemberEvents[i], i),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class TeacherSettingsScreen extends StatefulWidget {
  const TeacherSettingsScreen({super.key});

  @override
  State<TeacherSettingsScreen> createState() => _TeacherSettingsScreenState();
}

class _TeacherSettingsScreenState extends State<TeacherSettingsScreen> {
  bool _notifications = true;
  bool _sound = true;
  bool _darkMode = false;

  Widget _switchRow(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 13, color: AppColors.muted),
      ),
      value: value,
      activeThumbColor: TeacherColors.brown,
      activeTrackColor: TeacherColors.brown.withValues(alpha: 0.4),
      onChanged: onChanged,
    );
  }

  Widget _linkRow(String title) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      onTap: () => _snack(context, 'Demo'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Material(
              color: AppColors.card,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppColors.line),
              ),
              child: Column(
                children: [
                  _switchRow(
                    'Notifications',
                    'Announcements and reminders',
                    _notifications,
                    (v) => setState(() => _notifications = v),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _switchRow(
                    'Sound',
                    'Play sounds for alerts',
                    _sound,
                    (v) => setState(() => _sound = v),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _switchRow(
                    'Dark mode',
                    'Use a dark appearance',
                    _darkMode,
                    (v) => setState(() => _darkMode = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: AppColors.card,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppColors.line),
              ),
              child: Column(
                children: [
                  _linkRow('About'),
                  const Divider(height: 1, color: AppColors.line),
                  _linkRow('Privacy policy'),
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

// ---------------------------------------------------------------------------
// Study-material file detail
// ---------------------------------------------------------------------------

/// Generic detail for a study-material file. Depends only on the passed
/// title/subtitle — never on any list — so TeacherStudyMaterialScreen rows
/// can reuse it directly.
class TeacherFileDetailScreen extends StatelessWidget {
  const TeacherFileDetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('File details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.blueSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.description_outlined,
                color: AppColors.blue,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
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
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            _brownButton(
              'Open file (demo)',
              () => _snack(context, 'Demo — file preview not available.'),
              icon: Icons.open_in_new_outlined,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
