import 'package:flutter/material.dart';

import '../../../../shared/widgets/mailmind_design.dart';
import '../../../../theme/app_theme.dart';
import '../../data/services/feedback_service.dart';

class FeedbackScreen extends StatefulWidget {
  final bool showScaffold;

  const FeedbackScreen({
    super.key,
    this.showScaffold = false,
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final feedbackService = FeedbackService();
  final feedbackController = TextEditingController();

  bool isSubmitting = false;
  int rating = 5;

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  Future<void> submitFeedback() async {
    final message = feedbackController.text.trim();

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your feedback.')),
      );
      return;
    }

    try {
      setState(() {
        isSubmitting = true;
      });

      await feedbackService.submitFeedback(
        message: message,
        rating: rating,
      );

      if (!mounted) return;
      feedbackController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback submitted. Thank you.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = MailMindBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(18, widget.showScaffold ? 8 : 18, 18, 110),
          children: [
            if (!widget.showScaffold)
              Text(
                'Feedback',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            const SizedBox(height: 24),
            Center(
              child: MailMindCard(
                padding: const EdgeInsets.all(30),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEDE9FE), Color(0xFFFFFFFF)],
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 78,
                  color: AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'We value your feedback',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Help us improve MailMind by sharing your thoughts and suggestions.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => IconButton(
                  onPressed: () => setState(() => rating = index + 1),
                  icon: Icon(
                    index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: AppTheme.warning,
                    size: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            MailMindCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    controller: feedbackController,
                    minLines: 7,
                    maxLines: 10,
                    maxLength: 1000,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      hintText: 'Tell us what you think...',
                      alignLabelWithHint: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      counterText: '',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${feedbackController.text.length}/1000',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GradientButton(
              onPressed: isSubmitting ? null : submitFeedback,
              icon: isSubmitting ? null : Icons.send_rounded,
              child: isSubmitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit Feedback'),
            ),
            const SizedBox(height: 26),
            Text(
              'Thank you. Your feedback helps us build a better experience.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );

    if (widget.showScaffold) {
      return Scaffold(
        appBar: AppBar(title: const Text('Feedback')),
        body: content,
      );
    }

    return content;
  }
}
