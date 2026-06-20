import 'package:flutter/material.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../data/services/chat_service.dart';
import '../models/chat_message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();
  final chatService = ChatService();
  final List<ChatMessage> messages = [];

  bool isLoading = false;
  String? error;

  Future<void> sendMessage() async {
    final query = controller.text.trim();
    if (query.isEmpty) return;

    setState(() {
      messages.add(ChatMessage(message: query, isUser: true));
      isLoading = true;
      error = null;
    });

    controller.clear();
    scrollToBottom();

    try {
      final result = await chatService.sendMessage(query);
      setState(() {
        messages.add(
          ChatMessage(
            message: result.answer,
            isUser: false,
            memoriesUsed: result.memoriesUsed,
            emailsUsed: result.emailsUsed,
          ),
        );
      });
      scrollToBottom();
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
      scrollToBottom();
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MailMindBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chat',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.history_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const MailMindLogo(size: 88),
                            const SizedBox(height: 24),
                            Text(
                              'Ask MailMind anything\nabout your emails',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Summaries, follow-ups, deadlines, context, and smart next steps.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 24),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                _PromptChip(
                                  label: 'Show important emails',
                                  onTap: () => _usePrompt('Show important emails'),
                                ),
                                _PromptChip(
                                  label: 'What are my tasks today?',
                                  onTap: () => _usePrompt('What are my tasks today?'),
                                ),
                                _PromptChip(
                                  label: 'Summarize important emails',
                                  onTap: () => _usePrompt('Summarize important emails'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      itemCount: messages.length + (isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length && isLoading) {
                          return const TypingIndicator();
                        }
                        return ChatBubble(message: messages[index]);
                      },
                    ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 96),
                child: MailMindCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => isLoading ? null : sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Ask MailMind anything...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primary, AppTheme.accent],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
                          onPressed: isLoading ? null : sendMessage,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _usePrompt(String value) {
    controller.text = value;
    controller.selection = TextSelection.collapsed(offset: value.length);
  }
}

class _PromptChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PromptChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Text(label),
      avatar: const Icon(Icons.auto_awesome_rounded, size: 16),
      side: const BorderSide(color: AppTheme.border),
      backgroundColor: Colors.white,
      labelStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: AppTheme.primary,
            fontWeight: FontWeight.w700,
          ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
