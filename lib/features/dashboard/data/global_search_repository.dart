import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../users/data/user_repository.dart';

final globalSearchRepositoryProvider = Provider<GlobalSearchRepository>((ref) {
  return GlobalSearchRepository(ref.watch(firebaseFirestoreProvider));
});

enum GlobalSearchResultType {
  user,
  mentor,
  lesson,
  event,
  feedback,
  notification,
}

class GlobalSearchResult {
  final GlobalSearchResultType type;
  final String title;
  final String subtitle;
  final String searchableText;
  final String destination;

  const GlobalSearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.searchableText,
    required this.destination,
  });

  bool matches(String query) => searchableText.contains(query);
}

class GlobalSearchRepository {
  final FirebaseFirestore _firestore;

  GlobalSearchRepository(this._firestore);

  Future<List<GlobalSearchResult>> loadIndex() async {
    final snapshots = await Future.wait([
      _firestore.collection('users').get(),
      _firestore.collection('lessons').get(),
      _firestore.collection('events').get(),
      _firestore.collection('feedback').get(),
      _firestore.collection('notifications').get(),
    ]);

    final results = <GlobalSearchResult>[];

    for (final doc in snapshots[0].docs) {
      final data = doc.data();
      final isMentor = data['isMentor'] == true || data['role'] == 'mentor';
      final type = isMentor
          ? GlobalSearchResultType.mentor
          : GlobalSearchResultType.user;
      final name = _firstString(data, ['fullName', 'name', 'displayName']);
      final username = _string(data['username']);
      final email = _string(data['email']);
      results.add(
        GlobalSearchResult(
          type: type,
          title: name.isEmpty ? 'Unnamed user' : name,
          subtitle: [
            if (username.isNotEmpty) '@$username',
            if (email.isNotEmpty) email,
          ].join(' · '),
          searchableText: [
            name,
            username,
            email,
            _string(data['country']),
          ].join(' ').toLowerCase(),
          destination: isMentor ? '/mentors/${doc.id}' : '/users/${doc.id}',
        ),
      );
    }

    for (final doc in snapshots[1].docs) {
      final data = doc.data();
      final title = _string(data['lessonTitle']);
      final topic = _string(data['topic']);
      final week = _string(data['week']);
      final day = _string(data['day']);
      results.add(
        GlobalSearchResult(
          type: GlobalSearchResultType.lesson,
          title: title.isEmpty ? 'Untitled lesson' : title,
          subtitle: topic.isNotEmpty ? topic : 'Week $week, Day $day',
          searchableText: [
            title,
            topic,
            _string(data['bibleVerse']),
            _strings(data['keyBibleReferences']),
          ].join(' ').toLowerCase(),
          destination: '/content/lessons',
        ),
      );
    }

    for (final doc in snapshots[2].docs) {
      final data = doc.data();
      final title = _string(data['title']);
      final location = _string(data['location']);
      results.add(
        GlobalSearchResult(
          type: GlobalSearchResultType.event,
          title: title.isEmpty ? 'Untitled event' : title,
          subtitle: location,
          searchableText: [
            title,
            location,
            _string(data['notes']),
          ].join(' ').toLowerCase(),
          destination: '/events',
        ),
      );
    }

    for (final doc in snapshots[3].docs) {
      final data = doc.data();
      final name = _string(data['name']);
      final username = _string(data['username']);
      final message = _string(data['message']);
      results.add(
        GlobalSearchResult(
          type: GlobalSearchResultType.feedback,
          title: name.isEmpty ? 'Feedback' : name,
          subtitle: [
            if (username.isNotEmpty) '@$username',
            message,
          ].where((part) => part.isNotEmpty).join(' · '),
          searchableText: [
            name,
            username,
            _string(data['categoryLabel']),
            message,
          ].join(' ').toLowerCase(),
          destination: '/feedback/${doc.id}',
        ),
      );
    }

    for (final doc in snapshots[4].docs) {
      final data = doc.data();
      final title = _string(data['title']);
      final message = _string(data['message']);
      results.add(
        GlobalSearchResult(
          type: GlobalSearchResultType.notification,
          title: title.isEmpty ? 'Notification' : title,
          subtitle: message,
          searchableText: '$title $message'.toLowerCase(),
          destination: '/notifications/${doc.id}',
        ),
      );
    }

    return results;
  }

  static String _firstString(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = _string(data[key]);
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  static String _strings(Object? value) {
    if (value is! Iterable) return '';
    return value.map(_string).where((value) => value.isNotEmpty).join(' ');
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';
}
