// Parent Homework list (P-04) and Homework detail (P-05).
//
// Figma governs copy and data (docs/spec-parent.md §4). The list shows
// Riya Singh's four homework rows with All / Due / Overdue / Done
// filters; the detail shows the row's description and — for the Algebra
// row only — its worksheet attachment.
import 'package:flutter/material.dart';

import '../shared.dart';

/// Due / overdue / done status of a homework item, with the pill colours
/// from the Figma spec (§4.1).
enum HomeworkStatus {
  due('Due', AppColors.amberSoft, AppColors.amber),
  overdue('Overdue', AppColors.roseSoft, AppColors.rose),
  done('Done', AppColors.sageSoft, AppColors.sageDark);

  const HomeworkStatus(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;
}

/// One homework row. Immutable; the detail screen takes the tapped item.
///
/// Only the Algebra row has a description and attachment in the Figma
/// design. The other rows' descriptions are one honest sentence each,
/// written from the row title (§4.2: "not specified in design"), and
/// they have no attachment section.
class HomeworkItem {
  const HomeworkItem({
    required this.title,
    required this.subject,
    required this.due,
    required this.dueDetail,
    required this.status,
    required this.description,
    this.attachmentName,
    this.attachmentMeta,
  });

  final String title;
  final String subject;

  /// Row due line, e.g. 'Due Fri, 21 Nov 2026'.
  final String due;

  /// Detail due line, e.g. 'Due Friday, 21 November 2026 · Submit before
  /// 8:00 AM'. For rows 2–4 this is the row due line expanded to full
  /// weekday/month names; the "Submit before 8:00 AM" suffix is only
  /// specified for the Algebra row.
  final String dueDetail;

  final HomeworkStatus status;
  final String description;

  /// Attachment file name, e.g. 'Linear-Equations-Worksheet.pdf'.
  /// Null when the design specifies no attachment for this row.
  final String? attachmentName;

  /// Attachment meta line, e.g. '2 pages · 1.2 MB'.
  final String? attachmentMeta;
}

/// The four homework rows from spec §4.1, verbatim.
const List<HomeworkItem> _homeworkItems = [
  HomeworkItem(
    title: 'Algebra: Linear equations',
    subject: 'Mathematics',
    due: 'Due Fri, 21 Nov 2026',
    dueDetail: 'Due Friday, 21 November 2026 · Submit before 8:00 AM',
    status: HomeworkStatus.due,
    description:
        'Solve all problems from Exercise 4.2 (Q1–Q10) in your maths notebook. Show each step clearly and draw the graph for Q8. Bring your notebook to class on Friday for checking.',
    attachmentName: 'Linear-Equations-Worksheet.pdf',
    attachmentMeta: '2 pages · 1.2 MB',
  ),
  HomeworkItem(
    title: 'Write a paragraph on Diwali',
    subject: 'English',
    due: 'Due Sat, 22 Nov 2026',
    dueDetail: 'Due Saturday, 22 November 2026',
    status: HomeworkStatus.due,
    description: 'Write a paragraph on Diwali in your English notebook.',
  ),
  HomeworkItem(
    title: 'Solar System model notes',
    subject: 'Science',
    due: 'Due Mon, 17 Nov 2026',
    dueDetail: 'Due Monday, 17 November 2026',
    status: HomeworkStatus.overdue,
    description: 'Prepare notes on the Solar System model for your Science class.',
  ),
  HomeworkItem(
    title: 'Read Chapter 5 — The French Revolution',
    subject: 'Social Science',
    due: 'Submitted Tue, 18 Nov 2026',
    dueDetail: 'Submitted Tuesday, 18 November 2026',
    status: HomeworkStatus.done,
    description:
        'Read Chapter 5 — The French Revolution and note the key events.',
  ),
];

/// Small rounded pill (12 Semi Bold), as in the Figma `pillA` style.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// P-04 · Parent — Homework. Filter chips filter the list (local state);
/// tapping a row pushes [HomeworkDetailScreen] with that item.
class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  String _filter = 'All';

  List<HomeworkItem> get _filtered {
    if (_filter == 'All') return _homeworkItems;
    return _homeworkItems
        .where((item) => item.status.label == _filter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(title: const Text('Homework')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Riya Singh · Class 8 • Section A',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            FilterChips(
              options: const ['All', 'Due', 'Overdue', 'Done'],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  // Mock data: nothing to reload, but the pull gesture
                  // is part of the design ("Pull to refresh").
                  await Future.delayed(const Duration(milliseconds: 300));
                },
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              'Nothing here',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) =>
                            _homeworkCard(context, filtered[index]),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Showing ${filtered.length} of ${_homeworkItems.length} · Pull to refresh',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeworkCard(BuildContext context, HomeworkItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => HomeworkDetailScreen(item: item),
            ),
          ),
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
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _Pill(
                      label: item.status.label,
                      background: item.status.background,
                      foreground: item.status.foreground,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.subject,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.due,
                  style: const TextStyle(
                    fontSize: 12,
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

/// P-05 · Parent — Homework detail. Title, subject + status pills, due
/// line, description, and the attachment section only when the item has
/// one (only the Algebra row does).
class HomeworkDetailScreen extends StatelessWidget {
  const HomeworkDetailScreen({super.key, required this.item});

  final HomeworkItem item;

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
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
                height: 30 / 24,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                _Pill(
                  label: item.subject,
                  background: AppColors.blueSoft,
                  foreground: AppColors.blue,
                ),
                _Pill(
                  label: item.status.label,
                  background: item.status.background,
                  foreground: item.status.foreground,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              item.dueDetail,
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Text(
              item.description,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.ink,
                height: 24 / 16,
              ),
            ),
            if (item.attachmentName != null) ...[
              const SizedBox(height: 32),
              const Text(
                'Attachment',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              _attachmentCard(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _attachmentCard(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        // Mock: no file opener is wired in the design, so tapping only
        // shows a snackbar.
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Opening…')),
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
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.roseSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'PDF',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rose,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.attachmentName!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.attachmentMeta!,
                      style: const TextStyle(
                        fontSize: 12,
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
    );
  }
}
