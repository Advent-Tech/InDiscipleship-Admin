import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/feedback/application/feedback_providers.dart';
import 'package:indiscipleship_admin/features/feedback/domain/feedback_model.dart';
import 'package:indiscipleship_admin/features/feedback/presentation/feedback_list_screen.dart';

void main() {
  testWidgets('feedback list lays out with an empty result', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          feedbackStreamProvider.overrideWith(
            (ref) => Stream<List<FeedbackModel>>.value(const []),
          ),
        ],
        child: const MaterialApp(home: FeedbackListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('No feedback found.'), findsOneWidget);
  });

  testWidgets(
    'feedback search matches visible fields and ignores hidden category',
    (tester) async {
      final feedback = FeedbackModel(
        id: 'feedback-1',
        category: 'other_suggestions',
        categoryLabel: 'Other suggestions',
        createdAt: null,
        message: 'A helpful note.',
        name: 'Alice Smith',
        rating: 5,
        uid: 'user-1',
        username: 'alice_user',
        isBookmarked: false,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            feedbackStreamProvider.overrideWith(
              (ref) => Stream<List<FeedbackModel>>.value([feedback]),
            ),
          ],
          child: const MaterialApp(home: FeedbackListScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const Key('feedbackSearchField'));
      for (final query in ['Alice Smith', 'alice_user', 'helpful']) {
        await tester.enterText(searchField, query);
        await tester.pumpAndSettle();
        expect(find.byType(ListTile), findsOneWidget);
      }

      await tester.enterText(searchField, 'G');
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNothing);

      await tester.enterText(searchField, 'not found');
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('No feedback found.'), findsOneWidget);
    },
  );
}
