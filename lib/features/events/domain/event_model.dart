import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final DateTime eventDateTime;
  final String location;
  final String notes;
  final double? price;
  final String? registrationLink;
  final String? imageUrl;
  final String? imageStoragePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.eventDateTime,
    required this.location,
    required this.notes,
    this.price,
    this.registrationLink,
    this.imageUrl,
    this.imageStoragePath,
    this.createdAt,
    this.updatedAt,
  });

  factory EventModel.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    final eventDate = data['eventDateTime'];
    return EventModel(
      id: documentId,
      title: data['title'] as String? ?? '',
      eventDateTime: eventDate is Timestamp
          ? eventDate.toDate()
          : DateTime.tryParse(eventDate?.toString() ?? '') ?? DateTime.now(),
      location: data['location'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      price: data['price'] is num && (data['price'] as num) > 0
          ? (data['price'] as num).toDouble()
          : null,
      registrationLink: _readOptionalString(data['registrationLink']),
      imageUrl: _readOptionalString(data['imageUrl']),
      imageStoragePath: _readOptionalString(data['imageStoragePath']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'eventDateTime': Timestamp.fromDate(eventDateTime),
    'location': location,
    'notes': notes,
    'price': price,
    'registrationLink': registrationLink,
    'imageUrl': imageUrl,
    'imageStoragePath': imageStoragePath,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };

  static String? _readOptionalString(Object? value) {
    final stringValue = value?.toString().trim();
    return stringValue == null || stringValue.isEmpty ? null : stringValue;
  }
}
