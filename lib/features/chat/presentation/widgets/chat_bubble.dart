import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../models/chat_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        margin: const EdgeInsets.symmetric(vertical: 7),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: isUser
              ? const LinearGradient(colors: [AppTheme.primary, AppTheme.accent])
              : null,
          color: isUser ? null : Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 6),
            bottomRight: Radius.circular(isUser ? 6 : 18),
          ),
          border: isUser ? null : Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isUser)
              Text(
                message.message,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.white,
                      height: 1.45,
                    ),
              )
            else
              MarkdownBody(
                data: message.message,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                  p: Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.45),
                ),
              ),
            if (!isUser && (message.memoriesUsed?.isNotEmpty ?? false))
              _SourceExpansion(
                title: 'Memories Used',
                icon: Icons.psychology_rounded,
                values: message.memoriesUsed!,
              ),
            if (!isUser && (message.emailsUsed?.isNotEmpty ?? false))
              _SourceExpansion(
                title: 'Emails Used',
                icon: Icons.mail_rounded,
                values: message.emailsUsed!,
              ),
          ],
        ),
      ),
    );
  }
}

class _SourceExpansion extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> values;

  const _SourceExpansion({
    required this.title,
    required this.icon,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          leading: Icon(icon, color: AppTheme.primary, size: 18),
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
          ),
          children: values
              .map(
                (value) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    _friendlyValue(value),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  String _friendlyValue(String value) {
    final trimmed = value.trim();
    final uuidLike = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (uuidLike.hasMatch(trimmed)) return 'Referenced MailMind context';
    return trimmed;
  }
}
