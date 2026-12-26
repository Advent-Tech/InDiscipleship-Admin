import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/global_search_repository.dart';

class GlobalSearchDialog extends ConsumerStatefulWidget {
  final ValueChanged<GlobalSearchResult> onResultSelected;

  const GlobalSearchDialog({super.key, required this.onResultSelected});

  @override
  ConsumerState<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends ConsumerState<GlobalSearchDialog> {
  String _query = '';
  Future<List<GlobalSearchResult>>? _indexFuture;

  void _updateQuery(String value) {
    setState(() {
      _query = value.trim().toLowerCase();
      if (_query.isNotEmpty) {
        _indexFuture ??= ref.read(globalSearchRepositoryProvider).loadIndex();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Search all records',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Close search',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search users, mentors, lessons, events, feedback...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: _updateQuery,
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_query.isEmpty) {
      return const Center(
        child: Text(
          'Type to search users, mentors, lessons, events, feedback, and notifications.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return FutureBuilder<List<GlobalSearchResult>>(
      future: _indexFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Search failed: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.danger),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _indexFuture = ref
                        .read(globalSearchRepositoryProvider)
                        .loadIndex();
                  }),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final matches = snapshot.data!
            .where((result) => result.matches(_query))
            .take(50)
            .toList();
        if (matches.isEmpty) {
          return const Center(
            child: Text(
              'No matching records found.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView.separated(
          itemCount: matches.length,
          separatorBuilder: (context, index) =>
              const Divider(height: 1, color: AppColors.border),
          itemBuilder: (context, index) {
            final result = matches[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Icon(
                  _iconFor(result.type),
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              title: Text(result.title),
              subtitle: Text(
                result.subtitle.isEmpty
                    ? _labelFor(result.type)
                    : '${_labelFor(result.type)} · ${result.subtitle}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pop();
                widget.onResultSelected(result);
              },
            );
          },
        );
      },
    );
  }

  IconData _iconFor(GlobalSearchResultType type) {
    return switch (type) {
      GlobalSearchResultType.user => Icons.person_outline,
      GlobalSearchResultType.mentor => Icons.school_outlined,
      GlobalSearchResultType.lesson => Icons.menu_book_outlined,
      GlobalSearchResultType.event => Icons.event_outlined,
      GlobalSearchResultType.feedback => Icons.feedback_outlined,
      GlobalSearchResultType.notification => Icons.notifications_outlined,
    };
  }

  String _labelFor(GlobalSearchResultType type) {
    return switch (type) {
      GlobalSearchResultType.user => 'User',
      GlobalSearchResultType.mentor => 'Mentor',
      GlobalSearchResultType.lesson => 'Lesson',
      GlobalSearchResultType.event => 'Event',
      GlobalSearchResultType.feedback => 'Feedback',
      GlobalSearchResultType.notification => 'Notification',
    };
  }
}
