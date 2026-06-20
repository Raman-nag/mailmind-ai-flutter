import 'package:flutter/material.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../data/models/email_model.dart';
import '../../data/services/email_service.dart';
import 'email_detail_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late Future<List<EmailModel>> emails;
  String filter = 'All';

  final filters = const ['All', 'Unread', 'High', 'Medium', 'Low'];

  @override
  void initState() {
    super.initState();
    loadEmails();
  }

  void loadEmails() {
    emails = EmailService().getEmails();
  }

  Future<void> refreshEmails() async {
    setState(() {
      loadEmails();
    });
    await emails;
  }

  List<EmailModel> _filtered(List<EmailModel> list) {
    if (filter == 'All' || filter == 'Unread') return list;
    return list
        .where((email) => email.priority.toUpperCase() == filter.toUpperCase())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return MailMindBackground(
      child: SafeArea(
        bottom: false,
        child: FutureBuilder<List<EmailModel>>(
          future: emails,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: MailMindCard(
                    child: Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }

            final emailList = _filtered(snapshot.data ?? []);

            return RefreshIndicator(
              onRefresh: refreshEmails,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Inbox',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.search_rounded),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = filters[index];
                        final selected = filter == item;
                        return ChoiceChip(
                          label: Text(item),
                          selected: selected,
                          onSelected: (_) => setState(() => filter = item),
                          selectedColor: AppTheme.primary,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          side: const BorderSide(color: AppTheme.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (emailList.isEmpty)
                    SizedBox(
                      height: 420,
                      child: Center(
                        child: MailMindCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.inbox_rounded,
                                size: 48,
                                color: AppTheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No emails found',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pull to refresh after syncing Gmail.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ...emailList.map(
                      (email) => _EmailCard(
                        email: email,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EmailDetailScreen(email: email),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmailCard extends StatelessWidget {
  final EmailModel email;
  final VoidCallback onTap;

  const _EmailCard({required this.email, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final preview = email.summary.isNotEmpty ? email.summary : email.body;

    return MailMindCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: priorityColor(email.priority).withOpacity(0.13),
              foregroundColor: priorityColor(email.priority),
              child: Text(
                initialsFor(email.sender),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          email.subject.isNotEmpty ? email.subject : 'Untitled email',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _timeLabel(email.receivedAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email.sender,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (email.priority.isNotEmpty) PriorityChip(label: email.priority),
                      if (email.category.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        _SoftChip(label: email.category),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeLabel(String value) {
    if (value.isEmpty) return '';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    final hour = parsed.hour > 12 ? parsed.hour - 12 : parsed.hour;
    final minute = parsed.minute.toString().padLeft(2, '0');
    final suffix = parsed.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}

class _SoftChip extends StatelessWidget {
  final String label;

  const _SoftChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
