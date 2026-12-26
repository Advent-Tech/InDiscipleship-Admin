import 'package:cloud_firestore/cloud_firestore.dart';

class LessonModel {
  final String lessonId;
  final int week;
  final int day;
  final String lessonTitle;
  final String topic;
  final String bibleVerse;
  final List<String> keyBibleReferences;
  final List<String> checkIn;
  final List<String> lastChallenge;
  final List<String> connect;
  final List<String> discover;
  final List<String> challenge;
  final List<String> stillThirsty;
  final List<String> stillThirstyVerses;
  // final List<String> verseOfTheDay;
  final int estimatedMinutes;
  final String chapterVideoLink;
  final bool isPublished;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final String? updatedBy;

  LessonModel({
    required this.lessonId,
    required this.week,
    required this.day,
    required this.lessonTitle,
    required this.topic,
    required this.bibleVerse,
    this.keyBibleReferences = const [],
    required this.checkIn,
    required this.lastChallenge,
    required this.connect,
    required this.discover,
    required this.challenge,
    required this.stillThirsty,
    this.stillThirstyVerses = const [],
    // this.verseOfTheDay = const [],
    required this.estimatedMinutes,
    this.chapterVideoLink = '',
    this.isPublished = false,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      lessonId: json['lessonId'] as String? ?? '',
      week: json['week'] as int? ?? 1,
      day: json['day'] as int? ?? 1,
      lessonTitle: json['lessonTitle'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      bibleVerse: json['bibleVerse'] as String? ?? '',
      keyBibleReferences:
          (json['keyBibleReferences'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      checkIn:
          (json['checkIn'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      lastChallenge:
          (json['lastChallenge'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      connect:
          (json['connect'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      discover:
          (json['discover'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      challenge:
          (json['challenge'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      stillThirsty:
          (json['stillThirsty'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      stillThirstyVerses:
          (json['stillThirstyVerses'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      // verseOfTheDay:
      //     (json['verseOfTheDay'] as List<dynamic>?)
      //         ?.map((e) => e.toString())
      //         .toList() ??
      //     [],
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 12,
      chapterVideoLink: json['chapterVideoLink'] as String? ?? '',
      isPublished: json['isPublished'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] as Timestamp).toDate()
          : null,
      createdBy: json['createdBy'] as String?,
      updatedBy: json['updatedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lessonId': lessonId,
      'week': week,
      'day': day,
      'lessonTitle': lessonTitle,
      'topic': topic,
      'bibleVerse': bibleVerse,
      'keyBibleReferences': keyBibleReferences,
      'checkIn': checkIn,
      'lastChallenge': lastChallenge,
      'connect': connect,
      'discover': discover,
      'challenge': challenge,
      'stillThirsty': stillThirsty,
      'stillThirstyVerses': stillThirstyVerses,
      // 'verseOfTheDay': verseOfTheDay,
      'estimatedMinutes': estimatedMinutes,
      'chapterVideoLink': chapterVideoLink,
      'isPublished': isPublished,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (createdBy != null) 'createdBy': createdBy,
      if (updatedBy != null) 'updatedBy': updatedBy,
    };
  }

  LessonModel copyWith({
    String? lessonId,
    int? week,
    int? day,
    String? lessonTitle,
    String? topic,
    String? bibleVerse,
    List<String>? keyBibleReferences,
    List<String>? checkIn,
    List<String>? lastChallenge,
    List<String>? connect,
    List<String>? discover,
    List<String>? challenge,
    List<String>? stillThirsty,
    List<String>? stillThirstyVerses,
    // List<String>? verseOfTheDay,
    int? estimatedMinutes,
    String? chapterVideoLink,
    bool? isPublished,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
  }) {
    return LessonModel(
      lessonId: lessonId ?? this.lessonId,
      week: week ?? this.week,
      day: day ?? this.day,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      topic: topic ?? this.topic,
      bibleVerse: bibleVerse ?? this.bibleVerse,
      keyBibleReferences: keyBibleReferences ?? this.keyBibleReferences,
      checkIn: checkIn ?? this.checkIn,
      lastChallenge: lastChallenge ?? this.lastChallenge,
      connect: connect ?? this.connect,
      discover: discover ?? this.discover,
      challenge: challenge ?? this.challenge,
      stillThirsty: stillThirsty ?? this.stillThirsty,
      stillThirstyVerses: stillThirstyVerses ?? this.stillThirstyVerses,
      // verseOfTheDay: verseOfTheDay ?? this.verseOfTheDay,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      chapterVideoLink: chapterVideoLink ?? this.chapterVideoLink,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
}
