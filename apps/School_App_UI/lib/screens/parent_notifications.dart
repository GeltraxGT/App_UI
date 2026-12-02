// Parent Notifications list (P-12) and generic notice detail.
//
// Figma governs copy and data for the list (docs/spec-parent.md §7).
// Tapping a notification marks it read (local state) and opens the
// detail; "Mark all read" appears while any notification is unread
// (Simpedu_AppW behaviour, where Figma is silent). The detail screen is
// generic — it takes title / body / time / icon only, so the app's
// Announcements rows can reuse it too.
import 'package:flutter/material.dart';

import '../shared.dart';

/// One notification card. The icon is used by the detail screen only;
/// the list itself follows the Figma card layout (title, time, unread
/// dot, message) with no leading icon.
class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.message,
    required this.when,
    required this.icon,
  });

  final String title;
  final String message;
  final String when;
  final IconData icon;
}

/// The five notification cards from spec §7, verbatim (with the §2
/// persona substitutions applied). Note the design's own inconsistency,
/// preserved: notification 3 says ₹4,500 received while receipt
/// REC-2026-1042 is ₹8,500.
const List<_NotificationItem> _notifications = [
  _NotificationItem(
    title: 'Half Yearly results published',
    message: "Riya's Half Yearly marks are now available under Results.",
    when: '2h ago',
    icon: Icons.grade_outlined,
  ),
  _NotificationItem(
    title: 'Parent–Teacher Meeting',
    message:
        'PTM for Class 8 • Section A is on Saturday, 24 Oct at 10:00 AM.',
    when: '5h ago',
    icon: Icons.groups_outlined,
  ),
  _NotificationItem(
    title: 'Fee payment received',
    message: '₹4,500 received. Receipt REC-2026-1042 is in Fees.',
    when: '1d ago',
    icon: Icons.payments_outlined,
  ),
  _NotificationItem(
    title: 'Diwali holidays',
    message: 'School will remain closed from 7–10 November for Diwali.',
    when: '2d ago',
    icon: Icons.celebration_outlined,
  ),
  _NotificationItem(
    title: 'New homework assigned',
    message: 'Mathematics: Algebra worksheet is due on 24 October.',
    when: '3d ago',
    icon: Icons.assignment_outlined,
  ),
];

/// P-12 · Parent — Notifications. Unread cards show a blue dot and a
/// bold title; tapping one marks it read and opens [NoticeDetailScreen].
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  /// Read state, parallel to [_notifications]: the first two are unread.
  final List<bool> _unread = [true, true, false, false, false];

  bool get _hasUnread => _unread.contains(true);

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _unread.length; i++) {
        _unread[i] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_hasUnread)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'School updates & alerts',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _notifications.length; i++)
              _notificationCard(context, i),
          ],
        ),
      ),
    );
  }

  Widget _notificationCard(BuildContext context, int index) {
    final item = _notifications[index];
    final unread = _unread[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            setState(() => _unread[index] = false);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NoticeDetailScreen(
                  title: item.title,
                  body: item.message,
                  time: item.when,
                  icon: item.icon,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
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
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: unread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.when,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    if (unread) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: const BoxDecoration(
                          color: AppColors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 18 / 13,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Generic notice detail: icon tile, title, time, full body text.
///
/// Deliberately independent of the Figma notification list, so the
/// app's Announcements rows can reuse it with their own title / body /
/// time / icon.
class NoticeDetailScreen extends StatelessWidget {
  const NoticeDetailScreen({
    super.key,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
  });

  final String title;
  final String body;
  final String time;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            iconTile(icon, AppColors.blue, AppColors.blueSoft, size: 56),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              time,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Text(
              body,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
