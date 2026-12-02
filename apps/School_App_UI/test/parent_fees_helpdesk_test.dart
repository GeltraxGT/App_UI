// Widget tests for the parent fee + help-desk screens
// (lib/screens/parent_fees.dart, lib/screens/parent_helpdesk.dart).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_ui/screens/parent_fees.dart';
import 'package:school_app_ui/screens/parent_helpdesk.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR), like
/// test/school_test.dart.
Future<void> pumpPage(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pumpAndSettle();
}

/// Finds a FilterChips/ChoiceChip option by its label text.
Finder chip(String label) {
  return find.byWidgetPredicate(
    (w) => w is ChoiceChip && (w.label as Text).data == label,
  );
}

void main() {
  group('FeeSummaryScreen', () {
    testWidgets('shows paid / due tiles and the three invoices',
        (tester) async {
      await pumpPage(tester, const FeeSummaryScreen());

      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('₹42,000'), findsOneWidget);
      expect(find.text('Due'), findsOneWidget);
      expect(find.text('₹8,500'), findsWidgets);
      expect(find.text('Receipt no. REC-2026-1042'), findsOneWidget);
      expect(find.text('Receipt no. REC-2026-0987'), findsOneWidget);
      expect(find.text('Receipt no. REC-2026-0911'), findsOneWidget);
    });

    testWidgets('tapping an invoice row opens its detail', (tester) async {
      await pumpPage(tester, const FeeSummaryScreen());

      await tester.tap(find.text('Receipt no. REC-2026-1042'));
      await tester.pumpAndSettle();

      expect(find.text('Receipt no. REC-2026-1042'), findsWidgets);
      expect(find.text('Paid on 5 November 2026'), findsOneWidget);
      expect(find.text('Tuition fee (Oct–Nov)'), findsOneWidget);
      expect(find.text('₹8,000'), findsOneWidget);
      expect(find.text('One-time fees'), findsOneWidget);
      expect(find.text('Late fee'), findsOneWidget);
      expect(find.text('Total paid'), findsOneWidget);
      expect(find.text('Method'), findsOneWidget);
      expect(find.text('UPI'), findsWidgets);
      expect(find.text('UPI/9283746510'), findsOneWidget);
      expect(
        find.text('Paid in full for Oct–Nov 2026'),
        findsOneWidget,
      );
    });

    testWidgets('other invoices show their own method and date',
        (tester) async {
      await pumpPage(tester, const FeeSummaryScreen());

      await tester.ensureVisible(find.text('Receipt no. REC-2026-0987'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Receipt no. REC-2026-0987'));
      await tester.pumpAndSettle();

      expect(find.text('Paid on 4 September 2026'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('Tuition fee'), findsOneWidget);
      expect(find.text('Total paid'), findsOneWidget);
    });

    testWidgets('due tile opens the unpaid invoice with Pay now',
        (tester) async {
      await pumpPage(tester, const FeeSummaryScreen());

      await tester.tap(find.text('Due'));
      await tester.pumpAndSettle();

      expect(find.text('Invoice · Oct–Nov 2026'), findsOneWidget);
      expect(find.text('Due on 5 November 2026'), findsOneWidget);
      expect(find.text('Due'), findsWidgets);
      expect(find.text('Pay now'), findsOneWidget);
      expect(find.text('Total due'), findsOneWidget);

      await tester.tap(find.text('Pay now'));
      await tester.pumpAndSettle();

      expect(find.text('Pay fee'), findsOneWidget);
      expect(find.text('Pay ₹8,500'), findsOneWidget);

      await tester.tap(find.text('Pay ₹8,500'));
      await tester.pumpAndSettle();

      expect(find.text('Payment of ₹8,500 successful (demo)'), findsOneWidget);
      expect(find.text('Payment method'), findsNothing);
    });
  });

  group('showMockPaymentSheet', () {
    testWidgets('method chips select and Pay calls onPaid', (tester) async {
      var paid = false;
      await pumpPage(
        tester,
        Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showMockPaymentSheet(
                    context,
                    amount: 8500,
                    onPaid: () => paid = true,
                  ),
                  child: const Text('Open sheet'),
                ),
              ),
            );
          },
        ),
      );

      await tester.tap(find.text('Open sheet'));
      await tester.pumpAndSettle();

      expect(find.text('₹8,500'), findsWidgets);
      expect(find.text('Demo payment — no real money moves.'), findsOneWidget);

      await tester.tap(chip('Cash'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay ₹8,500'));
      await tester.pumpAndSettle();

      expect(paid, isTrue);
      expect(find.text('Payment method'), findsNothing);
    });
  });

  group('PaymentHistoryScreen', () {
    testWidgets('lists the three paid invoices with method and date',
        (tester) async {
      await pumpPage(tester, const PaymentHistoryScreen());

      expect(find.text('Receipt no. REC-2026-1042'), findsOneWidget);
      expect(find.textContaining('Paid 5 Nov 2026 · UPI'), findsOneWidget);
      expect(find.textContaining('Paid 4 Sep 2026 · Cash'), findsOneWidget);
      expect(
        find.textContaining('Paid 2 Jul 2026 · Bank transfer'),
        findsOneWidget,
      );

      await tester.tap(find.text('Receipt no. REC-2026-0911'));
      await tester.pumpAndSettle();

      expect(find.text('Paid on 2 July 2026'), findsOneWidget);
      expect(find.text('Bank transfer'), findsOneWidget);
    });
  });

  group('ReceiptsScreen', () {
    testWidgets('download icon shows a mock saved message, row opens detail',
        (tester) async {
      await pumpPage(tester, const ReceiptsScreen());

      await tester.tap(find.byIcon(Icons.download_outlined).first);
      await tester.pumpAndSettle();

      expect(find.text('Receipt saved (demo)'), findsOneWidget);
      // Still on the receipts list — the icon tap did not navigate.
      expect(find.text('Download Receipt'), findsOneWidget);

      await tester.tap(find.text('Receipt no. REC-2026-0987'));
      await tester.pumpAndSettle();

      expect(find.text('Paid on 4 September 2026'), findsOneWidget);
    });
  });

  group('FeeCalendarScreen', () {
    testWidgets('shows paid and upcoming dues', (tester) async {
      await pumpPage(tester, const FeeCalendarScreen());

      expect(find.text('Oct–Nov 2026'), findsOneWidget);
      expect(find.text('Dec 2026–Jan 2027'), findsOneWidget);
      expect(find.text('Feb–Mar 2027'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Upcoming'), findsWidgets);
      expect(find.textContaining('Due 5 Jan 2027'), findsOneWidget);
      expect(find.textContaining('Due 5 Mar 2027'), findsOneWidget);

      await tester.tap(find.text('Dec 2026–Jan 2027'));
      await tester.pumpAndSettle();

      expect(find.text('Invoice · Dec 2026–Jan 2027'), findsOneWidget);
      expect(find.text('Due on 5 January 2027'), findsOneWidget);
      expect(find.text('Pay now'), findsOneWidget);
    });
  });

  group('HelpDeskScreen', () {
    testWidgets('lists the three tickets with statuses', (tester) async {
      await pumpPage(tester, const HelpDeskScreen());

      expect(find.text('Raise & track tickets'), findsOneWidget);
      expect(find.text('Bus route change request'), findsOneWidget);
      expect(find.text('ID card reprint'), findsOneWidget);
      expect(find.text('Fee receipt correction'), findsOneWidget);
      expect(find.text('Open'), findsWidgets);
      expect(find.text('Resolved'), findsWidgets);
    });

    testWidgets('Resolved filter shows only the resolved ticket',
        (tester) async {
      await pumpPage(tester, const HelpDeskScreen());

      await tester.tap(chip('Resolved'));
      await tester.pumpAndSettle();

      expect(find.text('Fee receipt correction'), findsOneWidget);
      expect(find.text('Bus route change request'), findsNothing);
      expect(find.text('ID card reprint'), findsNothing);
    });

    testWidgets('tapping a ticket opens its detail', (tester) async {
      await pumpPage(tester, const HelpDeskScreen());

      await tester.tap(find.text('Bus route change request'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ticket #TKT-1042 · Raised 18 Oct 2026'),
        findsOneWidget,
      );
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.textContaining('Sector 12 park gate'), findsOneWidget);
      expect(
        find.text('Last update · 20 Oct 2026 — School office'),
        findsOneWidget,
      );
    });

    testWidgets('ticket without Figma facts shows pill and title only',
        (tester) async {
      await pumpPage(tester, const HelpDeskScreen());

      await tester.tap(find.text('ID card reprint'));
      await tester.pumpAndSettle();

      expect(find.text('Ticket #TKT-1038 · Raised 12 Oct 2026'), findsOneWidget);
      expect(find.text('Description'), findsNothing);
    });
  });

  group('TicketDetailScreen', () {
    testWidgets('reply box appends a mock reply', (tester) async {
      await pumpPage(
        tester,
        TicketDetailScreen(ticket: helpDeskTickets[0]),
      );

      await tester.enterText(
        find.byType(TextField),
        'Please confirm the pickup point.',
      );
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(find.text('Please confirm the pickup point.'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Replies'), findsOneWidget);
    });
  });

  group('CreateTicketScreen', () {
    testWidgets('empty submit shows inline errors', (tester) async {
      await pumpPage(
        tester,
        _CreateHarness(onCreated: (_) {}),
      );

      await tester.tap(find.text('Open create ticket'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit ticket'));
      await tester.pump();

      expect(find.text('Enter a subject'), findsOneWidget);
      expect(find.text('Describe the issue'), findsOneWidget);
    });

    testWidgets('valid submit calls onCreated and pops', (tester) async {
      SupportTicket? created;
      await pumpPage(
        tester,
        _CreateHarness(
          onCreated: (ticket) => created = ticket,
        ),
      );

      await tester.tap(find.text('Open create ticket'));
      await tester.pumpAndSettle();

      await tester.tap(chip('Fees'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Bus pass lost',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Riya lost her bus pass on Monday.',
      );
      await tester.tap(find.text('Submit ticket'));
      await tester.pumpAndSettle();

      expect(created, isNotNull);
      expect(created!.title, 'Bus pass lost');
      expect(created!.category, 'Fees');
      expect(created!.status, 'Open');
      expect(created!.id, startsWith('TKT-'));
      // Popped back to the harness.
      expect(find.text('Open create ticket'), findsOneWidget);
    });

    testWidgets('created ticket appears at the top of the help-desk list',
        (tester) async {
      await pumpPage(tester, const HelpDeskScreen());

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Library book damaged',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'A library book came back with a torn page.',
      );
      await tester.tap(find.text('Submit ticket'));
      await tester.pumpAndSettle();

      expect(find.text('Ticket raised successfully.'), findsOneWidget);
      expect(find.text('Library book damaged'), findsOneWidget);
    });
  });
}

/// Harness that pushes the create screen so the pop-back can be
/// verified.
class _CreateHarness extends StatelessWidget {
  const _CreateHarness({required this.onCreated});

  final ValueChanged<SupportTicket> onCreated;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CreateTicketScreen(onCreated: onCreated),
            ),
          ),
          child: const Text('Open create ticket'),
        ),
      ),
    );
  }
}
