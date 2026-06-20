import 'package:flutter/material.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../data/models/email_model.dart';

class EmailDetailScreen extends StatelessWidget {
  final EmailModel email;

  const EmailDetailScreen({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: MailMindBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: Text(
                          'Email Details',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.star_border_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  MailMindCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 23,
                              backgroundColor:
                                  priorityColor(email.priority).withOpacity(0.13),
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
                                  Text(
                                    email.subject.isNotEmpty
                                        ? email.subject
                                        : 'Untitled email',
                                    style: Theme.of(context).textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'From ${email.sender}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            PriorityChip(label: email.priority),
                            if (email.category.isNotEmpty) _InfoChip(label: email.category),
                            if (email.deadline != null && email.deadline!.isNotEmpty)
                              _InfoChip(label: 'Due ${email.deadline}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailSection(
                    title: 'Summary',
                    icon: Icons.summarize_rounded,
                    child: Text(
                      email.summary.isNotEmpty ? email.summary : 'No summary available.',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailSection(
                    title: 'Action Items',
                    icon: Icons.checklist_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _actionItems(email.summary).map(
                        (item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                          color: AppTheme.textPrimary,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailSection(
                    title: 'Body',
                    icon: Icons.article_rounded,
                    child: Text(
                      email.body.isNotEmpty ? email.body : 'No body available.',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.55),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 24,
                child: GradientButton(
                  onPressed: () {},
                  icon: Icons.auto_awesome_rounded,
                  child: const Text('Ask MailMind About This Email'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _actionItems(String source) {
    final lines = source
        .split(RegExp(r'[\n\.]'))
        .map((line) => line.trim())
        .where((line) => line.length > 12)
        .take(3)
        .toList();
    if (lines.isEmpty) {
      return ['Review this email and decide whether follow-up is needed.'];
    }
    return lines;
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MailMindCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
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
