// Parent Profile rows — My Children, Documents and App Settings.
//
// These have no Figma frames; they are built as fully working mock
// screens in the app's house style, reusing the school's existing data
// (Riya Singh, Class 8 • Section A, sibling Aarav Sharma). Nothing here
// changes global state; all state is local.
import 'package:flutter/material.dart';

import '../shared.dart';

/// White card with the house shadow.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.child});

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

void _showDemoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// My Children — Riya plus her sibling Aarav. "Switch child" is a local
/// demo only; it does not change the app's global state.
class MyChildrenScreen extends StatelessWidget {
  const MyChildrenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Children')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          _ProfileCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundImage: AssetImage(
                    'assets/images/girl_portrait.webp',
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Riya Singh',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Class 8 • Section A',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sageSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Current',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.sageDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _ProfileCard(
            child: Row(
              children: [
                iconTile(
                  Icons.person_outline,
                  AppColors.blue,
                  AppColors.blueSoft,
                  size: 60,
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Aarav Sharma',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Class 5 • Section B',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () =>
                      _showDemoSnackBar(context, 'Switched to Aarav (demo)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.sageDark,
                    side: const BorderSide(color: AppColors.sageDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Switch child'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Documents — ID card, fee receipts, bonafide certificate and report
/// card. Download shows a "Saved (demo)" SnackBar.
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  static const _documents = [
    (
      title: 'ID card',
      subtitle: 'Valid till Mar 2027',
      icon: Icons.badge_outlined,
      color: AppColors.blue,
      bg: AppColors.blueSoft,
    ),
    (
      title: 'Fee receipts',
      subtitle: 'Term 2 • 2 receipts',
      icon: Icons.receipt_long_outlined,
      color: AppColors.amber,
      bg: AppColors.amberSoft,
    ),
    (
      title: 'Bonafide certificate',
      subtitle: 'Ready to download',
      icon: Icons.workspace_premium_outlined,
      color: AppColors.violet,
      bg: AppColors.violetSoft,
    ),
    (
      title: 'Report card',
      subtitle: 'Term 1 • 2026–27',
      icon: Icons.school_outlined,
      color: AppColors.teal,
      bg: AppColors.tealSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      body: ListView.separated(
        padding: const EdgeInsets.all(sidePadding),
        itemCount: _documents.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final document = _documents[index];
          return _ProfileCard(
            child: Row(
              children: [
                iconTile(document.icon, document.color, document.bg),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        document.subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _showDemoSnackBar(context, 'Saved (demo)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.sageDark,
                    side: const BorderSide(color: AppColors.sageDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Download'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// App Settings — notifications switch plus Language, Theme and Privacy
/// rows (demo SnackBars), and the two rows that navigate out via the
/// callbacks the parent agent supplies: Change password and Help &
/// Support.
class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({
    super.key,
    required this.onChangePassword,
    required this.onHelpDesk,
  });

  final VoidCallback onChangePassword;
  final VoidCallback onHelpDesk;

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  bool _notifications = true;

  Widget _settingsRow({
    required IconData icon,
    required Color color,
    required Color bg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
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
                const Icon(Icons.chevron_right, color: AppColors.muted),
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
      appBar: AppBar(title: const Text('App Settings')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          _ProfileCard(
            child: Row(
              children: [
                iconTile(
                  Icons.notifications_outlined,
                  AppColors.amber,
                  AppColors.amberSoft,
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Attendance, fees, announcements',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _notifications,
                  activeThumbColor: AppColors.sageDark,
                  onChanged: (value) {
                    setState(() => _notifications = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _settingsRow(
            icon: Icons.language_outlined,
            color: AppColors.blue,
            bg: AppColors.blueSoft,
            title: 'Language',
            subtitle: 'English',
            onTap: () =>
                _showDemoSnackBar(context, 'Language set to English (demo)'),
          ),
          _settingsRow(
            icon: Icons.light_mode_outlined,
            color: AppColors.amber,
            bg: AppColors.amberSoft,
            title: 'Theme',
            subtitle: 'Light',
            onTap: () =>
                _showDemoSnackBar(context, 'Theme set to Light (demo)'),
          ),
          _settingsRow(
            icon: Icons.lock_outline,
            color: AppColors.teal,
            bg: AppColors.tealSoft,
            title: 'Privacy',
            subtitle: 'Data and permissions',
            onTap: () => _showDemoSnackBar(context, 'Privacy settings (demo)'),
          ),
          _settingsRow(
            icon: Icons.key_outlined,
            color: AppColors.rose,
            bg: AppColors.roseSoft,
            title: 'Change password',
            subtitle: 'Update your account password',
            onTap: widget.onChangePassword,
          ),
          _settingsRow(
            icon: Icons.help_outline,
            color: AppColors.violet,
            bg: AppColors.violetSoft,
            title: 'Help & Support',
            subtitle: 'Get help or contact school',
            onTap: widget.onHelpDesk,
          ),
        ],
      ),
    );
  }
}
