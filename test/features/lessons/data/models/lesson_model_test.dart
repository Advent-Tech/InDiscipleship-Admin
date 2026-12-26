import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/lessons/data/models/lesson_model.dart';

void main() {
  group('LessonModel key Bible references', () {
    test('reads and writes key Bible references', () {
      final lesson = LessonModel.fromJson({
        'keyBibleReferences': ['Matthew 16:24', 'John 15:8'],
      });

      expect(lesson.keyBibleReferences, ['Matthew 16:24', 'John 15:8']);
      expect(lesson.toJson()['keyBibleReferences'], [
        'Matthew 16:24',
        'John 15:8',
      ]);
    });

    test('defaults key Bible references for older lesson data', () {
      final lesson = LessonModel.fromJson({});

      expect(lesson.keyBibleReferences, isEmpty);
      expect(
        lesson.copyWith(keyBibleReferences: ['John 13:35']).keyBibleReferences,
        ['John 13:35'],
      );
    });
  });

  group('LessonModel Still Thirsty verses', () {
    test('reads and writes Still Thirsty verses', () {
      final lesson = LessonModel.fromJson({
        'stillThirstyVerses': ['Psalm 42:1', 'John 7:37'],
      });

      expect(lesson.stillThirstyVerses, ['Psalm 42:1', 'John 7:37']);
      expect(lesson.toJson()['stillThirstyVerses'], [
        'Psalm 42:1',
        'John 7:37',
      ]);
    });

    test('defaults Still Thirsty verses for older lesson data', () {
      final lesson = LessonModel.fromJson({});

      expect(lesson.stillThirstyVerses, isEmpty);
      expect(
        lesson.copyWith(stillThirstyVerses: ['Psalm 23:1']).stillThirstyVerses,
        ['Psalm 23:1'],
      );
    });
  });

  // group('LessonModel verse of the day', () {
  //   test('reads and writes verse of the day', () {
  //     final lesson = LessonModel.fromJson({
  //       'verseOfTheDay': ['John 3:16'],
  //     });

  //     expect(lesson.verseOfTheDay, ['John 3:16']);
  //     expect(lesson.toJson()['verseOfTheDay'], ['John 3:16']);
  //   });

  //   test('defaults verse of the day for older lesson data', () {
  //     final lesson = LessonModel.fromJson({});

  //     expect(lesson.verseOfTheDay, isEmpty);
  //     expect(lesson.copyWith(verseOfTheDay: ['Psalm 23:1']).verseOfTheDay, [
  //       'Psalm 23:1',
  //     ]);
  //   });
  // });
}
