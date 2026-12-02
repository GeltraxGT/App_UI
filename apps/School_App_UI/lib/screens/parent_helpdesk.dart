// Parent help-desk screens: list (P-13), ticket detail (P-14) and
// create ticket (P-15). Built from docs/spec-parent.md §8 — Figma
// governs copy and mock data; the reply box and the Subject field
// follow the build contract (Figma has neither).
import 'package:flutter/material.dart';

import '../shared.dart';

/// One help-desk ticket. Category, priority, description and last
/// update exist only for TKT-1042 — Figma specifies none of them for
/// the other two tickets, so those fields are null there and the
/// detail screen shows only the status pill + title/subtitle.
class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.title,
    required this.status,
    required this.date,
    this.category,
    this.priority,
    this.description,
    this.lastUpdate,
  });

  /// e.g. 'TKT-1042'.
  final String id;

  /// e.g. 'Bus route change request'.
  final String title;

  /// 'Open' or 'Resolved'.
  final String status;

  /// e.g. '18 Oct 2026'.
  final String date;

  /// e.g. 'Transport'. Null when Figma specifies none.
  final String? category;

  /// e.g. 'Medium'. Null when Figma specifies none.
  final String? priority;

  /// Null when Figma specifies none.
  final String? description;

  /// e.g. 'Last update · 20 Oct 2026 — School office'.
  /// Null when Figma specifies none.
  final String? lastUpdate;

  bool get isResolved => status == 'Resolved';
}

/// The three Figma tickets (P-13 rows). Figma gives no ticket ids for
/// rows 2–3; TKT-1038 / TKT-1029 follow the descending-date pattern
/// of TKT-1042 (see build report).
const List<SupportTicket> helpDeskTickets = [
  SupportTicket(
    id: 'TKT-1042',
    title: 'Bus route change request',
    status: 'Open',
    date: '18 Oct 2026',
    category: 'Transport',
    priority: 'Medium',
    description:
        "We have moved to a new house in Sector 12. Requesting a change of Riya's bus route from Route 4 to Route 7 for the morning pickup, starting 1 November. The new pickup point is near the Sector 12 park gate.",
    lastUpdate: 'Last update · 20 Oct 2026 — School office',
  ),
  SupportTicket(
    id: 'TKT-1038',
    title: 'ID card reprint',
    status: 'Open',
    date: '12 Oct 2026',
  ),
  SupportTicket(
    id: 'TKT-1029',
    title: 'Fee receipt correction',
    status: 'Resolved',
    date: '2 Oct 2026',
  ),
];

/// Next ticket number after the existing ones. New tickets take
/// TKT-1043, then TKT-1044, and so on within the session.
int _nextTicketNumber = 1043;

String _nextTicketId() => 'TKT-${_nextTicketNumber++}';

String _todayLabel() {
  const months = [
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
  final now = DateTime.now();
  return '${now.day} ${months[now.month - 1]} ${now.year}';
}

/// Small status pill (Open / Resolved).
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

_Pill _statusPill(String status) {
  return status == 'Resolved'
      ? const _Pill(
          label: 'Resolved',
          bg: AppColors.sageSoft,
          fg: AppColors.sageDark,
        )
      : const _Pill(
          label: 'Open',
          bg: AppColors.amberSoft,
          fg: AppColors.amber,
        );
}

/// Black house CTA button. The P-15 submit keeps Figma's radius 16
/// (not the pill radius of the other black buttons).
class _BlackButton extends StatelessWidget {
  const _BlackButton({
    required this.label,
    required this.onPressed,
    this.radius = 999,
  });

  final String label;
  final VoidCallback onPressed;
  final double radius;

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
            borderRadius: BorderRadius.circular(radius),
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

/// 14 Semi Bold field label, as on the Figma create-ticket screen.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 20),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 14, color: AppColors.muted),
    filled: true,
    fillColor: AppColors.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.sageDark),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.rose),
    ),
  );
}

/// P-13 · Help desk. Filter chips (All / Open / Resolved), the three
/// tickets, and a black circular FAB that opens the create screen.
/// A created ticket is inserted at the top of the list.
class HelpDeskScreen extends StatefulWidget {
  const HelpDeskScreen({super.key});

  @override
  State<HelpDeskScreen> createState() => _HelpDeskScreenState();
}

class _HelpDeskScreenState extends State<HelpDeskScreen> {
  String _filter = 'All';
  final List<SupportTicket> _tickets = List.of(helpDeskTickets);

  List<SupportTicket> get _visible {
    if (_filter == 'All') return _tickets;
    return _tickets.where((t) => t.status == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Help desk'),
        backgroundColor: AppColors.paper,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CreateTicketScreen(
                onCreated: (ticket) {
                  setState(() => _tickets.insert(0, ticket));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ticket raised successfully.'),
                    ),
                  );
                },
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF111111),
        foregroundColor: Colors.white,
        tooltip: 'New ticket',
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Raise & track tickets',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            FilterChips(
              options: const ['All', 'Open', 'Resolved'],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 16),
            if (_tickets.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Column(
                    children: [
                      Text(
                        'No tickets yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Raise a ticket if you need help from the school office.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (visible.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Text(
                    'Nothing here',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
                  ),
                ),
              )
            else
              for (final ticket in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              TicketDetailScreen(ticket: ticket),
                        ),
                      ),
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
                              Icons.support_agent_outlined,
                              AppColors.blue,
                              AppColors.blueSoft,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ticket.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ticket.date,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _statusPill(ticket.status),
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

/// P-14 · Ticket detail. Subject as the AppBar title, the ticket
/// number + raised date, the status + facts card, the description
/// card, and a reply box: typing + Send appends a mock reply in
/// local state. Tickets without Figma facts/description show only
/// the status pill + title/subtitle.
class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key, required this.ticket});

  final SupportTicket ticket;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _replyController = TextEditingController();
  final List<String> _replies = [];

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _sendReply() {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _replies.add(text);
      _replyController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.ticket;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: Text(t.title),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Ticket #${t.id} · Raised ${t.date}',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Container(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _statusPill(t.status),
                  if (t.category != null || t.priority != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (t.category != null)
                          Expanded(
                            child: _Fact(
                              label: 'Category',
                              value: t.category!,
                            ),
                          ),
                        if (t.priority != null)
                          Expanded(
                            child: _Fact(
                              label: 'Priority',
                              value: t.priority!,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (t.description != null) ...[
              const SizedBox(height: 16),
              Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.description!,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.43,
                        color: AppColors.muted,
                      ),
                    ),
                    if (t.lastUpdate != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        t.lastUpdate!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (_replies.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Replies',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              for (final reply in _replies)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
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
                      const Text(
                        'You',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.sageDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reply,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: _fieldDecoration('Write a reply…'),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendReply(),
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: const Color(0xFF111111),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _sendReply,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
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
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

/// P-15 · Create ticket. Category chips (Transport / Fees /
/// Academics / Other), priority chips (Low / Medium / High), a
/// Subject field and a Description field, and a black "Submit ticket"
/// button. Empty subject/description show inline errors; on success
/// [onCreated] is called with the new ticket and the screen pops.
class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key, required this.onCreated});

  final ValueChanged<SupportTicket> onCreated;

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = 'Transport';
  String _priority = 'Medium';

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onCreated(
      SupportTicket(
        id: _nextTicketId(),
        title: _subjectController.text.trim(),
        status: 'Open',
        date: _todayLabel(),
        category: _category,
        priority: _priority,
        description: _descriptionController.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('New ticket'),
        backgroundColor: AppColors.paper,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: sidePadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                "Tell us what's wrong",
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              const _FieldLabel('Category'),
              FilterChips(
                options: const ['Transport', 'Fees', 'Academics', 'Other'],
                selected: _category,
                onSelected: (value) => setState(() => _category = value),
              ),
              const _FieldLabel('Priority'),
              FilterChips(
                options: const ['Low', 'Medium', 'High'],
                selected: _priority,
                onSelected: (value) => setState(() => _priority = value),
              ),
              const _FieldLabel('Subject'),
              TextFormField(
                controller: _subjectController,
                decoration: _fieldDecoration('What is this about?'),
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a subject'
                        : null,
              ),
              const _FieldLabel('Description'),
              TextFormField(
                controller: _descriptionController,
                decoration: _fieldDecoration(
                  'Describe the issue in a few lines…\n\nInclude dates, names or receipt numbers if relevant.',
                ),
                maxLines: 5,
                minLines: 3,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Describe the issue'
                        : null,
              ),
              const SizedBox(height: 24),
              _BlackButton(
                label: 'Submit ticket',
                radius: 16,
                onPressed: _submit,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
