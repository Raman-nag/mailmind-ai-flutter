import 'package:flutter/material.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../data/models/dashboard_action_item.dart';
import '../../data/models/dashboard_home_data.dart';
import '../../data/models/dashboard_recommendation.dart';
import '../../data/models/urgent_email_item.dart';
import '../../data/services/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final dashboardService = DashboardService();
  DashboardHomeData? dashboardData;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final result = await dashboardService.getDashboardHomeData();
      setState(() {
        dashboardData = result;
        error = null;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> refreshDashboard() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    await loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const MailMindBackground(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return MailMindBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: MailMindCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 42),
                  const SizedBox(height: 12),
                  Text(error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  GradientButton(
                    onPressed: refreshDashboard,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final data = dashboardData!;

    return MailMindBackground(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: refreshDashboard,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good morning, Test User',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Here is what is happening with your emails today.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Positioned(
                        right: 3,
                        top: 3,
                        child: Container(
                          width: 11,
                          height: 11,
                          decoration: const BoxDecoration(
                            color: AppTheme.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 108,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _StatCard(
                      icon: Icons.task_alt_rounded,
                      count: data.todayTasks.length,
                      label: 'Tasks',
                      color: AppTheme.success,
                    ),
                    _StatCard(
                      icon: Icons.event_rounded,
                      count: data.upcomingDeadlines.length,
                      label: 'Deadlines',
                      color: AppTheme.primary,
                    ),
                    _StatCard(
                      icon: Icons.priority_high_rounded,
                      count: data.urgentEmails.length,
                      label: 'Urgent',
                      color: AppTheme.danger,
                    ),
                    _StatCard(
                      icon: Icons.mark_email_unread_rounded,
                      count: data.recommendations.length,
                      label: 'Insights',
                      color: const Color(0xFF3B82F6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _SectionHeader(title: "Today's Overview"),
              const SizedBox(height: 12),
              _ActionSection(
                title: "Today's Tasks",
                icon: Icons.checklist_rounded,
                emptyMessage: 'No active tasks for today',
                children: data.todayTasks.take(3).map(_buildTaskTile).toList(),
              ),
              const SizedBox(height: 12),
              _ActionSection(
                title: 'Upcoming Deadlines',
                icon: Icons.calendar_month_rounded,
                emptyMessage: 'No upcoming deadlines',
                children: data.upcomingDeadlines.take(3).map(_buildDeadlineTile).toList(),
              ),
              const SizedBox(height: 12),
              _ActionSection(
                title: 'Urgent Emails',
                icon: Icons.local_fire_department_rounded,
                emptyMessage: 'No urgent emails',
                children: data.urgentEmails.take(4).map(_buildUrgentEmailTile).toList(),
              ),
              const SizedBox(height: 12),
              MailMindCard(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF3E8FF), Color(0xFFFFFFFF)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _IconBadge(icon: Icons.auto_awesome_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Recommendation',
                            style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      data.recommendationAnswer.isNotEmpty
                          ? data.recommendationAnswer
                          : 'You have ${data.urgentEmails.length} high-priority email(s) that may need attention.',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(height: 1.45),
                    ),
                    if (data.recommendations.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ...data.recommendations.take(2).map(_buildRecommendationTile),
                    ],
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () {},
                        child: const Text('Review Now'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskTile(DashboardActionItem task) {
    return _MiniTile(
      title: task.title,
      subtitle: task.status,
      icon: Icons.task_alt_rounded,
      trailing: PriorityChip(label: task.priority),
    );
  }

  Widget _buildDeadlineTile(DashboardActionItem deadline) {
    return _MiniTile(
      title: deadline.title,
      subtitle: _formatDueDate(deadline.dueDate),
      icon: Icons.event_rounded,
      trailing: PriorityChip(label: deadline.priority),
    );
  }

  Widget _buildUrgentEmailTile(UrgentEmailItem email) {
    return _MiniTile(
      title: email.subject,
      subtitle: email.sender,
      icon: Icons.mail_rounded,
      trailing: PriorityChip(label: email.priority),
    );
  }

  Widget _buildRecommendationTile(DashboardRecommendation recommendation) {
    final details = [recommendation.description, recommendation.reason]
        .where((value) => value.isNotEmpty)
        .join(' ');

    return _MiniTile(
      title: recommendation.title,
      subtitle: details,
      icon: Icons.tips_and_updates_rounded,
      trailing: PriorityChip(label: recommendation.priority),
    );
  }

  String _formatDueDate(String? dueDate) {
    if (dueDate == null || dueDate.isEmpty) return 'Due date not set';
    final parsedDate = DateTime.tryParse(dueDate);
    if (parsedDate == null) return dueDate;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
    final difference = dueDay.difference(today).inDays;

    if (difference == 0) return 'Due Today';
    if (difference == 1) return 'Due Tomorrow';
    if (difference > 1) return 'Due in $difference days';
    return 'Overdue';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 94,
      margin: const EdgeInsets.only(right: 10),
      child: MailMindCard(
        padding: const EdgeInsets.all(13),
        color: color.withOpacity(0.09),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const Spacer(),
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _ActionSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final String emptyMessage;
  final List<Widget> children;

  const _ActionSection({
    required this.title,
    required this.icon,
    required this.emptyMessage,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return MailMindCard(
      child: Column(
        children: [
          Row(
            children: [
              _IconBadge(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppTheme.primary),
            ],
          ),
          const SizedBox(height: 10),
          if (children.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(emptyMessage, style: Theme.of(context).textTheme.bodySmall),
            )
          else
            ...children,
        ],
      ),
    );
  }
}

class _MiniTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget trailing;

  const _MiniTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isNotEmpty ? title : 'Untitled',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;

  const _IconBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: AppTheme.primary, size: 20),
    );
  }
}
