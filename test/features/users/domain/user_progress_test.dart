import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/users/domain/user_progress.dart';

void main() {
  test('reads completed lesson count stored as a number', () {
    final progress = UserProgress.fromFirestore({
      'completedLessons': 54,
    }, 'user-1');

    expect(progress.completedLessonsCount, 54);
  });

  test('counts completed lessons stored as a list', () {
    final progress = UserProgress.fromFirestore({
      'completedLessons': ['lesson-1', 'lesson-2'],
    }, 'user-1');

    expect(progress.completedLessonsCount, 2);
  });
}
