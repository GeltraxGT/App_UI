// Parent fee screens: invoice detail (P-07), fee sub-screens and the
// mock payment sheet. Built from docs/spec-parent.md §5/§9 — Figma
// governs copy and mock data; amounts/dates are fixed Nov 2026 mocks.
import 'package:flutter/material.dart';

import '../shared.dart';

/// Shortens a full month name the way the P-06 paid lines do, e.g.
/// '5 November 2026' -> '5 Nov 2026'.
String _shortDate(String date) {
  return date
      .replaceAll('November', 'Nov')
      .replaceAll('September', 'Sep')
      .replaceAll('July', 'Jul')
      .replaceAll('January', 'Jan')
      .replaceAll('March', 'Mar');
}
String _inr(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '₹$buf';
}

/// One fee invoice. Paid invoices carry a receipt number, paid date,
/// method, transaction id and remarks; the due / upcoming invoices
/// carry a due date instead and no receipt number yet.
class Invoice {
  const Invoice({
    required this.months,
    required this.amount,
    required this.breakup,
    this.receiptNo,
    this.paidDate,
    this.method,
    this.transactionId,
    this.remarks,
    this.dueDate,
  });

  /// e.g. 'REC-2026-1042'. Null while the invoice is unpaid.
  final String? receiptNo;

  /// e.g. 'Oct–Nov 2026'.
  final String months;

  /// Amount in rupees, e.g. 8500.
  final int amount;

  /// (label, amount) lines, e.g. ('Tuition fee (Oct–Nov)', 8000).
  /// The total row is rendered from [amount], not from this list.
  final List<(String, int)> breakup;

  /// e.g. '5 November 2026'. Null while unpaid.
  final String? paidDate;

  /// e.g. 'UPI'. Null while unpaid.
  final String? method;

  /// e.g. 'UPI/9283746510'. Null when there is no transaction id
  /// (cash) or none is recorded.
  final String? transactionId;

  /// e.g. 'Paid in full for Oct–Nov 2026'. Null while unpaid.
  final String? remarks;

  /// e.g. '5 November 2026'. Set while unpaid.
  final String? dueDate;

  bool get isPaid => paidDate != null;

  /// Short paid line as shown on the P-06 invoice rows, e.g.
  /// 'Paid 5 Nov 2026 · UPI'.
  String get paidLine {
    if (paidDate == null) return '';
    final short = _shortDate(paidDate!);
    return method == null ? 'Paid $short' : 'Paid $short · $method';
  }
}

/// The three paid Figma invoices (P-06 rows, spec §5).
const List<Invoice> feeInvoices = [
  Invoice(
    receiptNo: 'REC-2026-1042',
    months: 'Oct–Nov 2026',
    amount: 8500,
    paidDate: '5 November 2026',
    method: 'UPI',
    transactionId: 'UPI/9283746510',
    remarks: 'Paid in full for Oct–Nov 2026',
    breakup: [
      ('Tuition fee (Oct–Nov)', 8000),
      ('One-time fees', 500),
      ('Late fee', 0),
    ],
  ),
  Invoice(
    receiptNo: 'REC-2026-0987',
    months: 'Aug–Sep 2026',
    amount: 8500,
    paidDate: '4 September 2026',
    method: 'Cash',
    transactionId: null,
    remarks: 'Paid in full for Aug–Sep 2026',
    breakup: [('Tuition fee', 8500)],
  ),
  Invoice(
    receiptNo: 'REC-2026-0911',
    months: 'Jun–Jul 2026',
    amount: 8500,
    paidDate: '2 July 2026',
    method: 'Bank transfer',
    transactionId: null,
    remarks: 'Paid in full for Jun–Jul 2026',
    breakup: [('Tuition fee', 8500)],
  ),
];

/// Paid to date this academic year (P-06 tile).
const int feePaidToDate = 42000;

/// Due amount (P-06 tile, "For Oct–Nov 2026").
const int feeDueAmount = 8500;

/// The unpaid Oct–Nov 2026 invoice behind the Due tile. Figma shows
/// both this due amount and the paid REC-2026-1042 for the same
/// months; both are kept as displayed (see build report).
const Invoice dueInvoice = Invoice(
  months: 'Oct–Nov 2026',
  amount: 8500,
  dueDate: '5 November 2026',
  breakup: [
    ('Tuition fee (Oct–Nov)', 8000),
    ('One-time fees', 500),
    ('Late fee', 0),
  ],
);

/// Upcoming dues. Only the Oct–Nov due date comes from Figma; these
/// follow the same 2-month ₹8,500 cycle the paid invoices show.
const List<Invoice> upcomingInvoices = [
  Invoice(
    months: 'Dec 2026–Jan 2027',
    amount: 8500,
    dueDate: '5 January 2027',
    breakup: [
      ('Tuition fee (Dec–Jan)', 8000),
      ('One-time fees', 500),
      ('Late fee', 0),
    ],
  ),
  Invoice(
    months: 'Feb–Mar 2027',
    amount: 8500,
    dueDate: '5 March 2027',
    breakup: [
      ('Tuition fee (Feb–Mar)', 8000),
      ('One-time fees', 500),
      ('Late fee', 0),
    ],
  ),
];

/// Small status pill (Paid / Due / Upcoming).
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// 20 Semi Bold section heading, as in the Figma detail screens.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// White card with the invoice's breakup lines and a total row.
class _BreakupCard extends StatelessWidget {
  const _BreakupCard({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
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
          for (final line in invoice.breakup)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      line.$1,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    _inr(line.$2),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(color: AppColors.line, height: 1),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    invoice.isPaid ? 'Total paid' : 'Total due',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Text(
                  _inr(invoice.amount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Black house CTA button (Figma `blackBtnA`: 56 high, pill radius).
class _BlackButton extends StatelessWidget {
  const _BlackButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF111111),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// One invoice row: receipt icon, receipt no. + months/paid line,
/// amount on the right. Taps open the invoice detail.
class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.invoice, required this.onTap});

  final Invoice invoice;
  final VoidCallback onTap;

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
                iconTile(
                  Icons.receipt_long_outlined,
                  AppColors.sageDark,
                  AppColors.sageSoft,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Receipt no. ${invoice.receiptNo}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${invoice.months} · ${invoice.paidLine}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _inr(invoice.amount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _openInvoice(BuildContext context, Invoice invoice) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => InvoiceDetailScreen(invoice: invoice),
    ),
  );
}

/// P-07 · Invoice detail. Shows the receipt number, big amount, paid
/// (or due) date, status pill, breakup card and payment facts. An
/// unpaid invoice shows a Due pill and a black Pay now button instead
/// of the payment facts.
class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final inv = invoice;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: Text(inv.receiptNo ?? 'Due invoice'),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              inv.receiptNo != null
                  ? 'Receipt no. ${inv.receiptNo}'
                  : 'Invoice · ${inv.months}',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Text(
              _inr(inv.amount),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              inv.isPaid
                  ? 'Paid on ${inv.paidDate}'
                  : 'Due on ${inv.dueDate}',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            if (inv.isPaid)
              const _Pill(
                label: 'Paid',
                bg: AppColors.sageSoft,
                fg: AppColors.sageDark,
              )
            else
              const _Pill(
                label: 'Due',
                bg: AppColors.amberSoft,
                fg: AppColors.amber,
              ),
            const _SectionHeading('Breakup'),
            _BreakupCard(invoice: inv),
            if (inv.isPaid) ...[
              const _SectionHeading('Payment details'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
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
                    _PaymentFact(label: 'Method', value: inv.method ?? '—'),
                    _PaymentFact(
                      label: 'Transaction ID',
                      value: inv.transactionId ?? '—',
                    ),
                    _PaymentFact(label: 'Remarks', value: inv.remarks ?? '—'),
                  ],
                ),
              ),
            ],
            if (!inv.isPaid) ...[
              const SizedBox(height: 24),
              _BlackButton(
                label: 'Pay now',
                onPressed: () => showMockPaymentSheet(
                  context,
                  amount: inv.amount,
                  onPaid: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Payment of ${_inr(inv.amount)} successful (demo)',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PaymentFact extends StatelessWidget {
  const _PaymentFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fee summary (the Fees screen's "Fee Summary" row): Paid / Due
/// tiles, the current-term breakup and the three invoice rows.
class FeeSummaryScreen extends StatelessWidget {
  const FeeSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Fee Summary'),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _SummaryTile(
                    label: 'Paid',
                    value: _inr(feePaidToDate),
                    sub: 'This academic year',
                    onTap: null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryTile(
                    label: 'Due',
                    value: _inr(feeDueAmount),
                    sub: 'For Oct–Nov 2026',
                    onTap: () => _openInvoice(context, dueInvoice),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _BlackButton(
              label: 'Pay now',
              onPressed: () => showMockPaymentSheet(
                context,
                amount: feeDueAmount,
                onPaid: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Payment of ${_inr(feeDueAmount)} successful (demo)',
                      ),
                    ),
                  );
                },
              ),
            ),
            const _SectionHeading('Breakup — current term'),
            const _BreakupCard(invoice: dueInvoice),
            const _SectionHeading('Invoices'),
            for (final inv in feeInvoices)
              _InvoiceRow(
                invoice: inv,
                onTap: () => _openInvoice(context, inv),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.sub,
    required this.onTap,
  });

  final String label;
  final String value;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: card,
      ),
    );
  }
}

/// Payment history (the Fees screen's "Payment History" row): the
/// three paid invoices with method + date. Taps open the detail.
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Payment History'),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            for (final inv in feeInvoices)
              _InvoiceRow(
                invoice: inv,
                onTap: () => _openInvoice(context, inv),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Receipts (the Fees screen's "Download Receipt" row): the three
/// receipts as download rows. Tapping a row opens the invoice detail;
/// the download icon shows a mock "saved" message (no real file).
class ReceiptsScreen extends StatelessWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Download Receipt'),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            for (final inv in feeInvoices)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _openInvoice(context, inv),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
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
                          iconTile(
                            Icons.receipt_long_outlined,
                            AppColors.teal,
                            AppColors.tealSoft,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Receipt no. ${inv.receiptNo}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${inv.months} · ${_inr(inv.amount)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Receipt saved (demo)'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.download_outlined),
                            color: AppColors.teal,
                            tooltip: 'Download receipt',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Fee calendar (the Fees screen's "Fee Calendar" row): the due-date
/// list. Only the Oct–Nov due date comes from Figma; the later ones
/// follow the same 2-month ₹8,500 cycle the invoices show.
class FeeCalendarScreen extends StatelessWidget {
  const FeeCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Fee Calendar'),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _DueRow(
              invoice: feeInvoices[0],
              statusLabel: 'Paid',
              statusBg: AppColors.sageSoft,
              statusFg: AppColors.sageDark,
            ),
            for (final inv in upcomingInvoices)
              _DueRow(
                invoice: inv,
                statusLabel: 'Upcoming',
                statusBg: AppColors.blueSoft,
                statusFg: AppColors.blue,
              ),
            const SizedBox(height: 12),
            const Text(
              'Later due dates follow the same 2-month cycle as the paid invoices.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DueRow extends StatelessWidget {
  const _DueRow({
    required this.invoice,
    required this.statusLabel,
    required this.statusBg,
    required this.statusFg,
  });

  final Invoice invoice;
  final String statusLabel;
  final Color statusBg;
  final Color statusFg;

  @override
  Widget build(BuildContext context) {
    final due = _shortDate(invoice.isPaid ? invoice.paidDate! : invoice.dueDate!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _openInvoice(context, invoice),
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
                iconTile(
                  Icons.calendar_month_outlined,
                  AppColors.blue,
                  AppColors.blueSoft,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoice.months,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        invoice.isPaid
                            ? 'Paid $due · ${_inr(invoice.amount)}'
                            : 'Due $due · ${_inr(invoice.amount)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                _Pill(label: statusLabel, bg: statusBg, fg: statusFg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mock payment sheet, callable from FeesScreen's Pay button and from
/// the due-invoice detail. Shows the amount, UPI / Card / Cash method
/// chips and a black "Pay ₹X" button; the button calls [onPaid] and
/// closes the sheet, and the caller shows the success message.
/// No real payment happens.
Future<void> showMockPaymentSheet(
  BuildContext context, {
  required int amount,
  required VoidCallback onPaid,
}) {
  var method = 'UPI';
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pay fee',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _inr(amount),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Demo payment — no real money moves.',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Payment method',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilterChips(
                    options: const ['UPI', 'Card', 'Cash'],
                    selected: method,
                    onSelected: (value) =>
                        setSheetState(() => method = value),
                  ),
                  const SizedBox(height: 20),
                  _BlackButton(
                    label: 'Pay ${_inr(amount)}',
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onPaid();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
