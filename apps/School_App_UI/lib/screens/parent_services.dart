// Parent "More Services" screens — the eight tiles on MoreServicesScreen.
//
// These have no Figma frames; they are built as fully working mock
// screens in the app's house style, reusing the school's existing data
// and copy (Riya Singh, Class 8 • Section A, Greenwood High, Nov 2026
// dates). Nothing here changes global state; all state is local.
import 'package:flutter/material.dart';

import '../shared.dart';

const _months = [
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
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// White card with the house shadow, used by all the service screens.
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: child,
    );
  }
}

/// Small status pill (Overdue / Available / Pending / ...).
class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.bg,
  });

  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(String label) {
  return InputDecoration(
    labelText: label,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}

ButtonStyle _primaryButtonStyle() {
  return FilledButton.styleFrom(
    backgroundColor: AppColors.sageDark,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  );
}

void _showDemoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Events — Annual Day, Sports Day and Science Exhibition, each with a
/// Register button that toggles to "Registered ✓" in local state.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  static const _events = [
    (
      title: 'Annual Day',
      date: '12 Dec 2026',
      venue: 'Main hall',
      icon: Icons.celebration_outlined,
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
    (
      title: 'Sports Day',
      date: '20 Dec 2026',
      venue: 'Playground',
      icon: Icons.sports_soccer_outlined,
      color: AppColors.blue,
      bg: AppColors.blueSoft,
    ),
    (
      title: 'Science Exhibition',
      date: '18 Jan 2027',
      venue: 'Auditorium',
      icon: Icons.science_outlined,
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
  ];

  final Set<int> _registered = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: ListView.separated(
        padding: const EdgeInsets.all(sidePadding),
        itemCount: _events.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final event = _events[index];
          final isRegistered = _registered.contains(index);
          return _ServiceCard(
            child: Row(
              children: [
                iconTile(event.icon, event.color, event.bg),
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
                        '${event.date} • ${event.venue}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                isRegistered
                    ? const _StatusPill(
                        label: 'Registered ✓',
                        color: AppColors.sageDark,
                        bg: AppColors.sageSoft,
                      )
                    : OutlinedButton(
                        onPressed: () {
                          setState(() => _registered.add(index));
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.sageDark,
                          side: const BorderSide(color: AppColors.sageDark),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Register'),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Transport — the three bus routes with pickup times, plus a live
/// location row (demo).
class TransportScreen extends StatelessWidget {
  const TransportScreen({super.key});

  static const _routes = [
    (
      title: 'Route 1 — Green Park',
      subtitle: 'Pickup 7:10 AM • Bus 12',
      icon: Icons.directions_bus_outlined,
      color: AppColors.blue,
      bg: AppColors.blueSoft,
    ),
    (
      title: 'Route 2 — Lake Town',
      subtitle: 'Pickup 7:25 AM • Bus 7',
      icon: Icons.directions_bus_outlined,
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
    (
      title: 'Route 3 — Old City',
      subtitle: 'Pickup 7:40 AM • Bus 4',
      icon: Icons.directions_bus_outlined,
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transport')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          ..._routes.map(
            (route) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ServiceCard(
                child: Row(
                  children: [
                    iconTile(route.icon, route.color, route.bg),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            route.subtitle,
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
          ),
          _ServiceCard(
            child: Row(
              children: [
                iconTile(
                  Icons.radar_outlined,
                  AppColors.sageDark,
                  AppColors.sageSoft,
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live location (demo)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'See where Riya’s bus is right now',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _showDemoSnackBar(
                    context,
                    'Bus is at Green Park, 10 min away (demo)',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.sageDark,
                    side: const BorderSide(color: AppColors.sageDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Track'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Library — issued books with due dates; Renew extends the due date by
/// 14 days in local state.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final List<({String title, DateTime issued, DateTime due})> _books = [
    (
      title: 'Wings of Fire',
      issued: DateTime(2026, 11, 18),
      due: DateTime(2026, 12, 1),
    ),
    (
      title: 'Malgudi Days',
      issued: DateTime(2026, 11, 25),
      due: DateTime(2026, 12, 9),
    ),
    (
      title: 'Charlotte’s Web',
      issued: DateTime(2026, 11, 28),
      due: DateTime(2026, 12, 12),
    ),
  ];

  bool _isOverdue(DateTime due) {
    // "Today" in the app's mock world is early Dec 2026.
    return due.isBefore(DateTime(2026, 12, 2));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: ListView.separated(
        padding: const EdgeInsets.all(sidePadding),
        itemCount: _books.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final book = _books[index];
          final overdue = _isOverdue(book.due);
          return _ServiceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    iconTile(
                      Icons.book_outlined,
                      AppColors.teal,
                      AppColors.tealSoft,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (overdue)
                      const _StatusPill(
                        label: 'Overdue',
                        color: AppColors.rose,
                        bg: AppColors.roseSoft,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Issued ${_fmtDate(book.issued)} • Due ${_fmtDate(book.due)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _books[index] = (
                          title: book.title,
                          issued: book.issued,
                          due: book.due.add(const Duration(days: 14)),
                        );
                      });
                      _showDemoSnackBar(
                        context,
                        'Renewed till ${_fmtDate(book.due.add(const Duration(days: 14)))}',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sageDark,
                      side: const BorderSide(color: AppColors.sageDark),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Renew'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Health — vaccination and checkup records, plus a "Report an illness"
/// form that notifies the school nurse (demo).
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  bool _showForm = false;
  final _childController = TextEditingController(text: 'Riya Singh');
  final _symptomsController = TextEditingController();
  final _dateController = TextEditingController(text: '02 Dec 2026');

  @override
  void dispose() {
    _childController.dispose();
    _symptomsController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  static const _records = [
    (
      title: 'Annual health checkup',
      subtitle: '12 Oct 2026 • Normal',
      status: 'Completed',
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
    (
      title: 'Tetanus booster',
      subtitle: '12 Oct 2026 • Vaccination',
      status: 'Done',
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
    (
      title: 'Next checkup',
      subtitle: 'Jan 2027 • Annual health checkup',
      status: 'Due',
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
  ];

  void _submitReport() {
    if (_symptomsController.text.trim().isEmpty) {
      _showDemoSnackBar(context, 'Please describe the symptoms');
      return;
    }
    setState(() {
      _showForm = false;
      _symptomsController.clear();
    });
    _showDemoSnackBar(context, 'Reported to the school nurse (demo)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          ..._records.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ServiceCard(
                child: Row(
                  children: [
                    iconTile(
                      Icons.favorite_outline,
                      AppColors.rose,
                      AppColors.roseSoft,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            record.subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StatusPill(
                      label: record.status,
                      color: record.color,
                      bg: record.bg,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: () => setState(() => _showForm = !_showForm),
            style: _primaryButtonStyle(),
            icon: const Icon(Icons.medical_services_outlined, size: 20),
            label: const Text('Report an illness'),
          ),
          if (_showForm) ...[
            const SizedBox(height: 12),
            _ServiceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _childController,
                    decoration: _fieldDecoration('Child'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _symptomsController,
                    decoration: _fieldDecoration('Symptoms'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _dateController,
                    decoration: _fieldDecoration('Date'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _submitReport,
                    style: _primaryButtonStyle(),
                    child: const Text('Submit report'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Allergies: None recorded',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// Certificates — Bonafide, Transfer Certificate and ID card. "Apply"
/// opens a purpose form and marks the certificate "Requested".
class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({super.key});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  // 'Available' | 'Apply' | 'Requested'
  final Map<String, String> _status = {
    'Bonafide certificate': 'Available',
    'Transfer Certificate': 'Apply',
    'ID card': 'Available',
  };

  static const _subtitles = {
    'Bonafide certificate': 'Ready to download',
    'Transfer Certificate': 'Not requested yet',
    'ID card': 'Valid till Mar 2027',
  };

  String? _applyingFor;
  final _purposeController = TextEditingController();

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  void _submitApplication() {
    final name = _applyingFor;
    if (name == null || _purposeController.text.trim().isEmpty) {
      _showDemoSnackBar(context, 'Please enter a purpose');
      return;
    }
    setState(() {
      _status[name] = 'Requested';
      _applyingFor = null;
      _purposeController.clear();
    });
    _showDemoSnackBar(context, 'Request submitted (demo)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Certificates')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          ..._status.keys.map((name) {
            final status = _status[name]!;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ServiceCard(
                child: Row(
                  children: [
                    iconTile(
                      Icons.workspace_premium_outlined,
                      AppColors.violet,
                      AppColors.violetSoft,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _subtitles[name]!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (status == 'Available')
                      const _StatusPill(
                        label: 'Available',
                        color: AppColors.sageDark,
                        bg: AppColors.sageSoft,
                      )
                    else if (status == 'Requested')
                      const _StatusPill(
                        label: 'Requested',
                        color: AppColors.amber,
                        bg: AppColors.amberSoft,
                      )
                    else
                      OutlinedButton(
                        onPressed: () {
                          setState(() => _applyingFor = name);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.sageDark,
                          side: const BorderSide(color: AppColors.sageDark),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Apply'),
                      ),
                  ],
                ),
              ),
            );
          }),
          if (_applyingFor != null) ...[
            const SizedBox(height: 4),
            _ServiceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Apply for $_applyingFor',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _purposeController,
                    decoration: _fieldDecoration('Purpose'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _submitApplication,
                    style: _primaryButtonStyle(),
                    child: const Text('Submit request'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Leave Request — form (from/to prefilled with next Monday–Tuesday)
/// plus the "Your requests" list; submitting adds a Pending request.
class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  final List<({String label, String status})> _requests = [
    (label: 'Sick leave — 18 Nov', status: 'Approved'),
    (label: 'Family function — 2 Dec', status: 'Pending'),
  ];

  // Next Monday–Tuesday from Wed 2 Dec 2026.
  final _fromController = TextEditingController(text: '07 Dec 2026');
  final _toController = TextEditingController(text: '08 Dec 2026');
  final _reasonController = TextEditingController();
  String? _reasonError;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_reasonController.text.trim().isEmpty) {
      setState(() => _reasonError = 'Please enter a reason');
      return;
    }
    final reason = _reasonController.text.trim();
    setState(() {
      _requests.insert(0, (
        label: '$reason — ${_fromController.text} to ${_toController.text}',
        status: 'Pending',
      ));
      _reasonController.clear();
      _reasonError = null;
    });
    _showDemoSnackBar(context, 'Leave request submitted (demo)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Request')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          const Text(
            'Your requests',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          ..._requests.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ServiceCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        request.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    _StatusPill(
                      label: request.status,
                      color: request.status == 'Approved'
                          ? AppColors.sageDark
                          : AppColors.amber,
                      bg: request.status == 'Approved'
                          ? AppColors.sageSoft
                          : AppColors.amberSoft,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'New request',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          _ServiceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _fromController,
                  decoration: _fieldDecoration('From'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _toController,
                  decoration: _fieldDecoration('To'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _reasonController,
                  decoration: _fieldDecoration('Reason')
                      .copyWith(errorText: _reasonError),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _submit,
                  style: _primaryButtonStyle(),
                  child: const Text('Submit request'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gallery — six album cards using the app's existing watercolor images.
/// Tapping a card shows how many photos it holds (demo).
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  static const _albums = [
    ('Annual Day', 'assets/images/girl_backpack.webp'),
    ('Sports Day', 'assets/images/girl_reading.webp'),
    ('Diwali', 'assets/images/books_stack.webp'),
    ('Science Fair', 'assets/images/girl_portrait.webp'),
    ('Picnic', 'assets/images/girl_backpack.webp'),
    ('Classroom', 'assets/images/girl_reading.webp'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(sidePadding),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
        children: _albums.map((album) {
          return Material(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => _showDemoSnackBar(context, '12 photos (demo)'),
              borderRadius: BorderRadius.circular(16),
              child: Container(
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Image.asset(album.$2, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        album.$1,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Feedback — category chips plus a message field. Empty messages are
/// rejected; a sent message shows a thank-you SnackBar and clears.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const _categories = ['Teaching', 'Transport', 'Food', 'Other'];

  String _category = 'Teaching';
  final _messageController = TextEditingController();
  String? _messageError;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_messageController.text.trim().isEmpty) {
      setState(() => _messageError = 'Please write your feedback');
      return;
    }
    setState(() {
      _messageController.clear();
      _messageError = null;
      _category = 'Teaching';
    });
    _showDemoSnackBar(context, 'Thank you! Your feedback was sent (demo)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          const Text(
            'Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          FilterChips(
            options: _categories,
            selected: _category,
            onSelected: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _messageController,
            decoration: _fieldDecoration('Your feedback')
                .copyWith(errorText: _messageError),
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submit,
            style: _primaryButtonStyle(),
            child: const Text('Send feedback'),
          ),
        ],
      ),
    );
  }
}
