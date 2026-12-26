import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/feedback/domain/feedback_model.dart';

void main() {
  test('reads feedback fields and bookmark state from Firestore', () {
    final createdAt = DateTime(2026, 11, 16, 17, 5, 39);
    final feedback = FeedbackModel.fromFirestore({
      'category': 'other_suggestions',
      'categoryLabel': 'Other suggestions',
      'createdAt': Timestamp.fromDate(createdAt),
      'message': 'A suggestion for the app.',
      'name': 'Aj',
      'rating': 2,
      'uid': 'user-1',
      'username': 'aj7',
      'isBookmarked': true,
    }, 'feedback-1');

    expect(feedback.id, 'feedback-1');
    expect(feedback.category, 'other_suggestions');
    expect(feedback.categoryLabel, 'Other suggestions');
    expect(feedback.createdAt, createdAt);
    expect(feedback.message, 'A suggestion for the app.');
    expect(feedback.name, 'Aj');
    expect(feedback.rating, 2);
    expect(feedback.uid, 'user-1');
    expect(feedback.username, 'aj7');
    expect(feedback.isBookmarked, isTrue);
  });

  test('handles older feedback documents without optional fields', () {
    final feedback = FeedbackModel.fromFirestore({
      'message': 'Older feedback',
    }, 'feedback-legacy');

    expect(feedback.createdAt, isNull);
    expect(feedback.rating, isNull);
    expect(feedback.isBookmarked, isFalse);
    expect(feedback.name, isEmpty);
    expect(feedback.username, isEmpty);
  });
}
