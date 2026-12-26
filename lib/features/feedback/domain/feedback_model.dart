import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackModel {
  final String id;
  final String category;
  final String categoryLabel;
  final DateTime? createdAt;
  final String message;
  final String name;
  final int? rating;
  final String uid;
  final String username;
  final bool isBookmarked;

  const FeedbackModel({
    required this.id,
    required this.category,
    required this.categoryLabel,
    required this.createdAt,
    required this.message,
    required this.name,
    required this.rating,
    required this.uid,
    required this.username,
    required this.isBookmarked,
  });

  factory FeedbackModel.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    final rawCreatedAt = data['createdAt'];
    final createdAt = switch (rawCreatedAt) {
      Timestamp value => value.toDate(),
      DateTime value => value,
      String value => DateTime.tryParse(value),
      _ => null,
    };

    return FeedbackModel(
      id: documentId,
      category: data['category'] as String? ?? '',
      categoryLabel: data['categoryLabel'] as String? ?? '',
      createdAt: createdAt,
      message: data['message'] as String? ?? '',
      name: data['name'] as String? ?? '',
      rating: (data['rating'] as num?)?.toInt(),
      uid: data['uid'] as String? ?? '',
      username: data['username'] as String? ?? '',
      isBookmarked: data['isBookmarked'] as bool? ?? false,
    );
  }
}
