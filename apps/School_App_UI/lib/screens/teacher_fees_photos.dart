// Teacher screens T-07 (Fee collection) and T-08 (Capture photos).
//
// Figma frames T-07/T-08 per docs/spec-teacher.md. Mock data only:
// fee/photo status is seeded from the Figma 5-row templates (in Figma
// order) and extended to the full TeacherData roster via a repeating
// pattern. No backend, no camera.
import 'dart:async';

import 'package:flutter/material.dart';

import '../shared.dart';

String _initials(String name) {
  final parts = name.split(' ');
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

/// Uniform sky/onind initials avatar used by T-07 and T-08 (spec §1.3).
Widget _studentAvatar(String name) {
  return CircleAvatar(
    radius: 20,
    backgroundColor: AppColors.blueSoft,
    child: Text(
      _initials(name),
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.blue,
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
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
    ),
  );
}

/// Figma small black pill button ("Record" / "Capture"): #111111,
/// radius 999, padding 14 x 8, label 12 Semi Bold white.
Widget _smallBlackButton(String label, VoidCallback onPressed) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF111111),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
      elevation: 0,
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

/// Figma small white outline pill button ("Retake"): white, 1px border,
/// radius 999, same padding, label 12 Semi Bold ink.
Widget _smallOutlineButton(String label, VoidCallback onPressed) {
  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.ink,
      side: const BorderSide(color: AppColors.line),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Horizontal class chips (short labels: VIII-A, VIII-B, ...).
Widget _classChips(
  List<String> classes,
  String selected,
  ValueChanged<String> onSelected,
) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final klass in classes) ...[
          ChoiceChip(
            label: Text(klass.replaceFirst('Class ', '')),
            selected: selected == klass,
            onSelected: (_) => onSelected(klass),
            selectedColor: TeacherColors.brown,
            backgroundColor: AppColors.card,
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected == klass ? Colors.white : AppColors.ink,
            ),
            side: BorderSide(
              color: selected == klass ? TeacherColors.brown : AppColors.line,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            showCheckmark: false,
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );
}

/// 2500 -> '2,500', 1000 -> '1,000'.
String _inr(int amount) {
  final s = amount.toString();
  if (s.length <= 3) return s;
  return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
}

// ---------------------------------------------------------------------------
// T-07 — Fee collection
// ---------------------------------------------------------------------------

enum _FeeStatus { paid, pending, noRecord }

class _FeeEntry {
  _FeeEntry({
    required this.roll,
    required this.name,
    required this.status,
    required this.amount,
  });

  final int roll;
  final String name;
  _FeeStatus status;
  final int amount;
}

/// Figma's 5 seed statuses in Figma order (spec §3.1), repeated down the
/// full roster: Paid ₹2,500 / Pending ₹2,500 due / Pending ₹2,500 due /
/// Paid ₹2,500 / No record ₹1,000 due. Row 5 keeps Figma's inconsistency:
/// its sub-line says "₹1,000 due" but the pill is "No record" and it has
/// no Record button.
const List<_FeeStatus> _feeSeed = [
  _FeeStatus.paid,
  _FeeStatus.pending,
  _FeeStatus.pending,
  _FeeStatus.paid,
  _FeeStatus.noRecord,
];

class FeeCollectionScreen extends StatefulWidget {
  const FeeCollectionScreen({super.key});

  @override
  State<FeeCollectionScreen> createState() => _FeeCollectionScreenState();
}

class _FeeCollectionScreenState extends State<FeeCollectionScreen> {
  String _className = 'Class VIII-A';
  final Map<String, List<_FeeEntry>> _entriesByClass = {};

  List<String> get _classNames =>
      TeacherData.myClasses.map((c) => c.name).toList();

  List<_FeeEntry> _entriesFor(String klass) {
    return _entriesByClass.putIfAbsent(klass, () {
      final roster = TeacherData.rosterFor(klass);
      return List.generate(roster.length, (i) {
        final status = _feeSeed[i % _feeSeed.length];
        return _FeeEntry(
          roll: roster[i].roll,
          name: roster[i].name,
          status: status,
          amount: status == _FeeStatus.noRecord ? 1000 : 2500,
        );
      });
    });
  }

  Future<void> _openRecord(_FeeEntry entry) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => _RecordPaymentDialog(
        studentName: entry.name,
        className: _className,
        dueAmount: entry.amount,
      ),
    );
    if (amount == null || !mounted) return;
    setState(() => entry.status = _FeeStatus.paid);
    _snack(context, 'Payment recorded.');
  }

  Widget _summaryTile(String label, String value, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _feeRow(_FeeEntry entry) {
    final sub = entry.status == _FeeStatus.paid
        ? '$_className · ₹${_inr(entry.amount)}'
        : '$_className · ₹${_inr(entry.amount)} due';
    final String pillLabel;
    final Color pillBg;
    final Color pillFg;
    switch (entry.status) {
      case _FeeStatus.paid:
        pillLabel = 'Paid';
        pillBg = TeacherColors.greenSoft;
        pillFg = TeacherColors.green;
      case _FeeStatus.pending:
        pillLabel = 'Pending';
        pillBg = AppColors.amberSoft;
        pillFg = AppColors.amber;
      case _FeeStatus.noRecord:
        pillLabel = 'No record';
        pillBg = AppColors.line;
        pillFg = AppColors.muted;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: entry.status == _FeeStatus.pending
              ? () => _openRecord(entry)
              : null,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                _studentAvatar(entry.name),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _pill(pillLabel, pillBg, pillFg),
                    if (entry.status == _FeeStatus.pending) ...[
                      const SizedBox(height: 6),
                      _smallBlackButton('Record', () => _openRecord(entry)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entriesFor(_className);
    return Scaffold(
      appBar: AppBar(title: const Text('Fee collection')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            // The AppBar carries the Figma header title; the body shows
            // the header subtitle (class + month).
            Text(
              '$_className · November',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            _classChips(
              _classNames,
              _className,
              (c) => setState(() => _className = c),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Figma totals are class-level values for all students,
                // not sums of the visible rows (spec §2 point 4).
                Expanded(
                  child: _summaryTile(
                    'Collected',
                    '₹1,20,000',
                    TeacherColors.greenSoft,
                    TeacherColors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryTile(
                    'Pending',
                    '₹45,000',
                    AppColors.amberSoft,
                    AppColors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final entry in entries) _feeRow(entry),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Record payment form (no Figma frame exists for it; behaviour follows
/// Simpedu_AppW per spec §3.2, with method chips instead of a dropdown).
class _RecordPaymentDialog extends StatefulWidget {
  const _RecordPaymentDialog({
    required this.studentName,
    required this.className,
    required this.dueAmount,
  });

  final String studentName;
  final String className;
  final int dueAmount;

  @override
  State<_RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<_RecordPaymentDialog> {
  static const _methods = [
    'Cash',
    'UPI',
    'Bank transfer',
    'Cheque',
    'Card',
    'Online',
  ];

  late final TextEditingController _amountController;
  final TextEditingController _remarksController = TextEditingController();
  String _method = 'Cash';
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountController =
        TextEditingController(text: widget.dueAmount.toString());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount greater than 0.');
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Record payment'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.studentName} · ${widget.className}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount (₹)',
                hintText: 'e.g. 2500',
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment method',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final method in _methods)
                  ChoiceChip(
                    label: Text(method),
                    selected: _method == method,
                    onSelected: (_) => setState(() => _method = method),
                    selectedColor: TeacherColors.brown,
                    backgroundColor: AppColors.card,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _method == method ? Colors.white : AppColors.ink,
                    ),
                    side: BorderSide(
                      color: _method == method
                          ? TeacherColors.brown
                          : AppColors.line,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    showCheckmark: false,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _remarksController,
              decoration: const InputDecoration(
                labelText: 'Remarks (optional)',
                hintText: 'Receipt note',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF111111),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            elevation: 0,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// T-08 — Capture photos
// ---------------------------------------------------------------------------

enum _PhotoStatus { uploaded, pending, uploading, failed }

class _PhotoEntry {
  _PhotoEntry({
    required this.roll,
    required this.name,
    required this.status,
  });

  final int roll;
  final String name;
  _PhotoStatus status;
}

/// Figma's 5 seed statuses in Figma order (spec §4.2), repeated down the
/// full roster: Uploaded / Pending / Uploading / Failed / Pending.
const List<_PhotoStatus> _photoSeed = [
  _PhotoStatus.uploaded,
  _PhotoStatus.pending,
  _PhotoStatus.uploading,
  _PhotoStatus.failed,
  _PhotoStatus.pending,
];

class CapturePhotosScreen extends StatefulWidget {
  const CapturePhotosScreen({super.key});

  @override
  State<CapturePhotosScreen> createState() => _CapturePhotosScreenState();
}

class _CapturePhotosScreenState extends State<CapturePhotosScreen> {
  String _className = 'Class VIII-A';
  final Map<String, List<_PhotoEntry>> _entriesByClass = {};
  final Map<_PhotoEntry, Timer> _timers = {};

  List<String> get _classNames =>
      TeacherData.myClasses.map((c) => c.name).toList();

  List<_PhotoEntry> _entriesFor(String klass) {
    return _entriesByClass.putIfAbsent(klass, () {
      final roster = TeacherData.rosterFor(klass);
      return List.generate(roster.length, (i) {
        return _PhotoEntry(
          roll: roster[i].roll,
          name: roster[i].name,
          status: _photoSeed[i % _photoSeed.length],
        );
      });
    });
  }

  @override
  void initState() {
    super.initState();
    for (final entry in _entriesFor(_className)) {
      if (entry.status == _PhotoStatus.uploading) {
        _scheduleCompletion(entry, silent: true);
      }
    }
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void _scheduleCompletion(_PhotoEntry entry, {required bool silent}) {
    _timers[entry]?.cancel();
    _timers[entry] = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => entry.status = _PhotoStatus.uploaded);
      if (!silent) _snack(context, 'Photo uploaded for ${entry.name}.');
    });
  }

  void _capture(_PhotoEntry entry) {
    setState(() => entry.status = _PhotoStatus.uploading);
    _scheduleCompletion(entry, silent: false);
  }

  /// Retake resets the row to Pending, then the same flow runs:
  /// Pending -> Uploading -> Uploaded.
  void _retake(_PhotoEntry entry) {
    setState(() => entry.status = _PhotoStatus.pending);
    _timers[entry]?.cancel();
    _timers[entry] = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => entry.status = _PhotoStatus.uploading);
      _scheduleCompletion(entry, silent: false);
    });
  }

  void _selectClass(String klass) {
    setState(() => _className = klass);
    for (final entry in _entriesFor(klass)) {
      if (entry.status == _PhotoStatus.uploading &&
          !_timers.containsKey(entry)) {
        _scheduleCompletion(entry, silent: true);
      }
    }
  }

  Widget _photoRow(_PhotoEntry entry) {
    final shortClass = _className.replaceFirst('Class ', '');
    final sub = 'Roll ${entry.roll} · $shortClass';
    final String pillLabel;
    final Color pillBg;
    final Color pillFg;
    switch (entry.status) {
      case _PhotoStatus.uploaded:
        pillLabel = 'Uploaded';
        pillBg = TeacherColors.greenSoft;
        pillFg = TeacherColors.green;
      case _PhotoStatus.pending:
        pillLabel = 'Pending';
        pillBg = AppColors.amberSoft;
        pillFg = AppColors.amber;
      case _PhotoStatus.uploading:
        pillLabel = 'Uploading';
        pillBg = AppColors.blueSoft;
        pillFg = AppColors.blue;
      case _PhotoStatus.failed:
        pillLabel = 'Failed';
        pillBg = AppColors.roseSoft;
        pillFg = AppColors.rose;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            _studentAvatar(entry.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _pill(pillLabel, pillBg, pillFg),
                if (entry.status == _PhotoStatus.pending) ...[
                  const SizedBox(height: 6),
                  _smallBlackButton('Capture', () => _capture(entry)),
                ],
                if (entry.status == _PhotoStatus.uploaded ||
                    entry.status == _PhotoStatus.failed) ...[
                  const SizedBox(height: 6),
                  _smallOutlineButton('Retake', () => _retake(entry)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entriesFor(_className);
    final uploadedCount = entries
        .where((e) => e.status == _PhotoStatus.uploaded)
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Capture photos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            // The AppBar carries the Figma header title; the body shows
            // the header subtitle.
            const Text(
              'Student ID photos',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            _classChips(_classNames, _className, _selectClass),
            const SizedBox(height: 12),
            // Simpedu_AppW addition, not in the Figma frame (spec §4.3).
            Text(
              '$uploadedCount of ${entries.length} uploaded',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Demo — photos are simulated, no camera is used.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            for (final entry in entries) _photoRow(entry),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
