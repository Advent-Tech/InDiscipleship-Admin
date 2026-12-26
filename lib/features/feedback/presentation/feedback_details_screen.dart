import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../application/feedback_providers.dart';
import '../domain/feedback_model.dart';

class FeedbackDetailsScreen extends ConsumerWidget {
  final String id;

  const FeedbackDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedbackAsync = ref.watch(feedbackDetailsProvider(id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Feedback Details'),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: feedbackAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(
            'Unable to load feedback: $error',
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
        data: (feedback) {
          if (feedback == null) {
            return const Center(child: Text('Feedback not found.'));
          }
          return _FeedbackDetails(feedback: feedback);
        },
      ),
    );
  }
}

class _FeedbackDetails extends ConsumerWidget {
  final FeedbackModel feedback;

  const _FeedbackDetails({required this.feedback});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateText = feedback.createdAt == null
        ? 'Date unavailable'
        : DateFormat('MMMM d, yyyy \'at\' h:mm a').format(feedback.createdAt!);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final title = Text(
                        feedback.categoryLabel.isEmpty
                            ? 'Feedback'
                            : feedback.categoryLabel,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      );
                      final actions = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: feedback.isBookmarked
                                ? 'Remove bookmark'
                                : 'Bookmark feedback',
                            onPressed: () => _setBookmarked(
                              context,
                              ref,
                              !feedback.isBookmarked,
                            ),
                            icon: Icon(
                              feedback.isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => _confirmDelete(context, ref),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Delete'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.danger,
                            ),
                          ),
                        ],
                      );
                      if (constraints.maxWidth < 560) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [title, actions],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: title),
                          actions,
                        ],
                      );
                    },
                  ),
                  const Divider(height: 32, color: AppColors.border),
                  Text(
                    feedback.message.isEmpty
                        ? 'No message provided.'
                        : feedback.message,
                    style: const TextStyle(fontSize: 17, height: 1.6),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 40,
                    runSpacing: 24,
                    children: [
                      _Info(
                        label: 'Name',
                        value: _valueOrFallback(feedback.name),
                      ),
                      _Info(
                        label: 'Username',
                        value: feedback.username.isEmpty
                            ? 'Not provided'
                            : '@${feedback.username}',
                      ),
                      _Info(label: 'Submitted', value: dateText),
                      _Info(
                        label: 'Category',
                        value: feedback.categoryLabel.isEmpty
                            ? _valueOrFallback(feedback.category)
                            : feedback.categoryLabel,
                      ),
                      _Info(
                        label: 'Rating',
                        value: feedback.rating == null
                            ? 'Not provided'
                            : '${feedback.rating} / 5',
                      ),
                      // _Info(
                      //   label: 'User ID',
                      //   value: _valueOrFallback(feedback.uid),
                      // ),
                      _Info(label: 'Feedback ID', value: feedback.id),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setBookmarked(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    try {
      await ref
          .read(feedbackRepositoryProvider)
          .setBookmarked(feedback.id, value);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update bookmark: $error'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete feedback?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(feedbackRepositoryProvider).deleteFeedback(feedback.id);
      if (context.mounted) context.go('/feedback');
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete feedback: $error'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          SelectableText(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

String _valueOrFallback(String value) => value.isEmpty ? 'Not provided' : value;
