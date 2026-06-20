import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/services/logout_helper.dart';
import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../../memory/presentation/screens/memory_screen.dart';
import '../../data/models/profile_model.dart';
import '../../data/services/gmail_service.dart';
import '../../data/services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final profileService = ProfileService();
  final gmailService = GmailService();

  bool isSyncing = false;
  ProfileModel? profile;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final result = await profileService.getProfile();
      setState(() {
        profile = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> connectGmail() async {
    try {
      final url = await gmailService.connectGmail();
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> syncGmail() async {
    try {
      setState(() {
        isSyncing = true;
      });

      final result = await gmailService.syncGmail();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Imported: ${result['imported_emails']} - Summarized: ${result['summarized_emails']}',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSyncing = false;
        });
      }
    }
  }

  Future<void> logout() async {
    await LogoutHelper.logout(context);
  }

  @override
  Widget build(BuildContext context) {
    return MailMindBackground(
      child: SafeArea(
        bottom: false,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: MailMindCard(child: Text(error!, textAlign: TextAlign.center)),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Profile',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      MailMindCard(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: AppTheme.primary.withOpacity(0.18),
                              child: Text(
                                initialsFor(profile!.fullName),
                                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              profile!.fullName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(profile!.email, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _InfoTile(
                        icon: Icons.badge_outlined,
                        title: 'User ID',
                        subtitle: profile!.id,
                        trailing: Icons.copy_rounded,
                      ),
                      const SizedBox(height: 14),
                      _ActionTile(
                        icon: Icons.g_mobiledata_rounded,
                        title: 'Connect Gmail',
                        onTap: connectGmail,
                      ),
                      _ActionTile(
                        icon: Icons.sync_rounded,
                        title: isSyncing ? 'Syncing Gmail...' : 'Sync Gmail',
                        loading: isSyncing,
                        onTap: isSyncing ? null : syncGmail,
                      ),
                      _ActionTile(
                        icon: Icons.psychology_rounded,
                        title: 'Manage Memories',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const MemoryScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      GradientButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text('Logout'),
                                content: const Text('Are you sure you want to logout?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Logout'),
                                  ),
                                ],
                              );
                            },
                          );
                          if (confirm == true) await logout();
                        },
                        icon: Icons.logout_rounded,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF3B3B), AppTheme.danger],
                        ),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final IconData? trailing;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return MailMindCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          if (trailing != null) Icon(trailing, color: AppTheme.primary, size: 18),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final bool loading;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MailMindCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          onTap: onTap,
          leading: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(icon, color: AppTheme.primary),
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
        ),
      ),
    );
  }
}
