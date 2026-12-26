import 'dart:typed_data';

import '../domain/event_model.dart';

abstract interface class EventRepository {
  Stream<List<EventModel>> watchEvents();

  Future<void> saveEvent(
    EventModel event, {
    Uint8List? imageBytes,
    String? imageContentType,
    bool removeImage = false,
  });

  Future<void> deleteEvent(EventModel event);
}
