// Parent Academics extras — Study Material, Syllabus and Progress
// Report, the three AcademicsScreen rows that previously opened a
// generic detail page.
//
// Numbers come from the app's own copy: the exam-detail marks are the
// Figma P-10 values (Mathematics 88, Science 85, Computer Science 84,
// Social Science 81, English 79, Hindi 76 — 493 of 600, 82% average)
// and attendance is 94%, matching the Progress Report mock row.
import 'package:flutter/material.dart';

import '../shared.dart';

/// White card with the house shadow.
class _AcademicsCard extends StatelessWidget {
  const _AcademicsCard({required this.child});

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

/// Study Material — files grouped by subject. Tapping a file opens its
/// detail page.
class ParentStudyMaterialScreen extends StatelessWidget {
  const ParentStudyMaterialScreen({super.key});

  static const _groups = [
    (subject: 'Mathematics', files: [('Algebra notes', 'PDF • 2.1 MB')]),
    (subject: 'Science', files: [('Solar System notes', 'PDF • 3.4 MB')]),
    (subject: 'English', files: [('Grammar workbook', 'PDF • 1.8 MB')]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Material')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          for (final group in _groups) ...[
            Text(
              group.subject,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            for (final file in group.files)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RowCard(
                  leading: iconTile(
                    Icons.description_outlined,
                    AppColors.blue,
                    AppColors.blueSoft,
                  ),
                  title: file.$1,
                  subtitle: file.$2,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StudyMaterialFileDetailScreen(
                          title: file.$1,
                          subtitle: '${group.subject} • ${file.$2}',
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Detail page for one study-material file, with a mock "Open PDF" action.
class StudyMaterialFileDetailScreen extends StatelessWidget {
  const StudyMaterialFileDetailScreen({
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
        padding: const EdgeInsets.all(sidePadding),
        children: [
          _AcademicsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                iconTile(
                  Icons.description_outlined,
                  AppColors.blue,
                  AppColors.blueSoft,
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _showDemoSnackBar(context, 'Opening PDF (demo)'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sageDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            label: const Text('Open PDF (demo)'),
          ),
        ],
      ),
    );
  }
}

/// Syllabus — Term 2 chapters per subject, as expandable tiles. Chapter
/// names come from the app's homework and syllabus copy where possible
/// (Algebra, Geometry, Light, Electricity, Grammar, Literature, Solar
/// System, The French Revolution).
class SyllabusScreen extends StatelessWidget {
  const SyllabusScreen({super.key});

  static const _subjects = [
    (
      name: 'Mathematics',
      chapters: ['Linear equations', 'Algebra', 'Geometry'],
    ),
    (name: 'Science', chapters: ['Solar System', 'Light', 'Electricity']),
    (name: 'English', chapters: ['Grammar', 'Literature', 'Essay writing']),
    (
      name: 'Social Science',
      chapters: [
        'The French Revolution',
        'Physical Features of India',
        'Sectors of the Indian Economy',
      ],
    ),
    (
      name: 'Computer',
      chapters: ['Computer Networks', 'MS Excel', 'Internet and Email'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Syllabus')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          const Text(
            'Term 2 • Class 8',
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          ..._subjects.map(
            (subject) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AcademicsCard(
                // The ExpansionTile's ListTiles paint their ink on the
                // nearest Material ancestor; a transparent Material
                // inside the white card keeps the splashes visible.
                child: Material(
                  color: Colors.transparent,
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    title: Text(
                      subject.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      '${subject.chapters.length} chapters',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                    children: subject.chapters
                        .map(
                          (chapter) => ListTile(
                            contentPadding: const EdgeInsets.only(left: 8),
                            leading: const Icon(
                              Icons.menu_book_outlined,
                              size: 20,
                              color: AppColors.sageDark,
                            ),
                            title: Text(
                              chapter,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress Report — overall 82% (493 of 600, Grade A) with the same six
/// subjects and marks as the exam detail, attendance 94%, and a mock
/// download button.
class ProgressReportScreen extends StatelessWidget {
  const ProgressReportScreen({super.key});

  static const _subjects = [
    ('Mathematics', 88),
    ('Science', 85),
    ('Computer Science', 84),
    ('Social Science', 81),
    ('English', 79),
    ('Hindi', 76),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress Report')),
      body: ListView(
        padding: const EdgeInsets.all(sidePadding),
        children: [
          _AcademicsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall score',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 4),
                const Text(
                  '82%',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '493 of 600 marks • Grade A',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    iconTile(
                      Icons.check_circle_outline,
                      AppColors.sageDark,
                      AppColors.sageSoft,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Attendance this term: 94%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Subject-wise scores',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          ..._subjects.map(
            (subject) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AcademicsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            subject.$1,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          '${subject.$2} / 100',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sageDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: subject.$2 / 100,
                        minHeight: 6,
                        backgroundColor: AppColors.line,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.sage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _showDemoSnackBar(context, 'Report saved (demo)'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sageDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.download_outlined, size: 20),
            label: const Text('Download report (demo)'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
