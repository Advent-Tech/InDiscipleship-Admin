import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../application/feedback_providers.dart';
import '../domain/feedback_model.dart';

enum _FeedbackFilter { all, bookmarked }

enum _FeedbackSort { newest, oldest }

class FeedbackListScreen extends ConsumerStatefulWidget {
  const FeedbackListScreen({super.key});

  @override
  ConsumerState<FeedbackListScreen> createState() => _FeedbackListScreenState();
}

class _FeedbackListScreenState extends ConsumerState<FeedbackListScreen> {
  _FeedbackFilter _filter = _FeedbackFilter.all;
  _FeedbackSort _sort = _FeedbackSort.newest;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final feedbackAsync = ref.watch(feedbackStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Feedback',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final controls = [
                      _buildFilterDropdown(),
                      _buildSortDropdown(),
                    ];
                    if (constraints.maxWidth < 520) {
                      return Column(
                        children: [
                          controls[0],
                          const SizedBox(height: 12),
                          controls[1],
                        ],
                      );
                    }
                    return Row(
                      children: [
                        SizedBox(width: 220, child: controls[0]),
                        const SizedBox(width: 12),
                        SizedBox(width: 220, child: controls[1]),
                      ],
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        key: const Key('feedbackSearchField'),
                        decoration: InputDecoration(
                          hintText: 'Search name, username, or feedback...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                        ),
                        onChanged: (value) => setState(
                          () => _searchQuery = value.trim().toLowerCase(),
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Expanded(
                      child: feedbackAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stackTrace) {
                          final denied =
                              error is FirebaseException &&
                              error.code == 'permission-denied';
                          return Center(
                            child: Text(
                              denied
                                  ? 'Feedback access is denied. Sign in with an active admin account.'
                                  : 'Unable to load feedback: $error',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.danger),
                            ),
                          );
                        },
                        data: _buildFeedbackList,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return DropdownButtonFormField<_FeedbackFilter>(
      isExpanded: true,
      initialValue: _filter,
      decoration: const InputDecoration(
        labelText: 'Show',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: const [
        DropdownMenuItem(
          value: _FeedbackFilter.all,
          child: Text('All feedback'),
        ),
        DropdownMenuItem(
          value: _FeedbackFilter.bookmarked,
          child: Text('Bookmarked feedback'),
        ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _filter = value);
      },
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<_FeedbackSort>(
      isExpanded: true,
      initialValue: _sort,
      decoration: const InputDecoration(
        labelText: 'Sort by created date',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: const [
        DropdownMenuItem(
          value: _FeedbackSort.newest,
          child: Text('Newest first'),
        ),
        DropdownMenuItem(
          value: _FeedbackSort.oldest,
          child: Text('Oldest first'),
        ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _sort = value);
      },
    );
  }

  Widget _buildFeedbackList(List<FeedbackModel> feedback) {
    final items =
        feedback
            .where(
              (item) =>
                  (_filter == _FeedbackFilter.all || item.isBookmarked) &&
                  _matchesSearch(item),
            )
            .toList()
          ..sort((a, b) {
            final aDate = a.createdAt;
            final bDate = b.createdAt;
            if (aDate == null) return bDate == null ? 0 : 1;
            if (bDate == null) return -1;
            final comparison = aDate.compareTo(bDate);
            return _sort == _FeedbackSort.newest ? -comparison : comparison;
          });

    if (items.isEmpty) {
      return Center(
        child: Text(
          _filter == _FeedbackFilter.bookmarked
              ? 'No bookmarked feedback.'
              : 'No feedback found.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, index) {
        final item = items[index];
        final displayName = item.name.isEmpty ? 'Unnamed user' : item.name;
        final username = item.username.isEmpty
            ? 'No username'
            : '@${item.username}';

        return ListTile(
          onTap: () => context.push('/feedback/${item.id}'),
          leading: CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: const Icon(
              Icons.feedback_outlined,
              color: AppColors.primary,
            ),
          ),
          title: Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          isThreeLine: true,
          trailing: SizedBox(
            width: 130,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (item.isBookmarked)
                  const Icon(
                    Icons.bookmark,
                    color: AppColors.primary,
                    size: 20,
                  ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    item.createdAt == null
                        ? 'Date unavailable'
                        : DateFormat('MMM d, yyyy').format(item.createdAt!),
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _matchesSearch(FeedbackModel item) {
    if (_searchQuery.isEmpty) return true;
    return item.name.toLowerCase().contains(_searchQuery) ||
        item.username.toLowerCase().contains(_searchQuery) ||
        item.message.toLowerCase().contains(_searchQuery);
  }
}
