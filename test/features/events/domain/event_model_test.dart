import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship_admin/features/events/domain/event_model.dart';

void main() {
  test('event data round-trips through Firestore fields', () {
    final eventDateTime = DateTime(2026, 11, 12, 18, 30);
    final event = EventModel(
      id: 'event-1',
      title: 'Community gathering',
      eventDateTime: eventDateTime,
      location: 'Community hall',
      notes: 'Bring a dish to share.',
      price: 100,
      registrationLink: 'https://example.com/register',
      imageUrl: 'https://example.com/event.jpg',
      imageStoragePath: 'events/event-1/cover',
    );

    final restored = EventModel.fromFirestore(event.toFirestore(), event.id);

    expect(restored.id, event.id);
    expect(restored.title, event.title);
    expect(restored.eventDateTime, eventDateTime);
    expect(restored.location, event.location);
    expect(restored.notes, event.notes);
    expect(restored.price, event.price);
    expect(restored.registrationLink, event.registrationLink);
    expect(restored.imageUrl, event.imageUrl);
    expect(restored.imageStoragePath, event.imageStoragePath);
  });

  test('reads event dates stored as strings', () {
    final event = EventModel.fromFirestore({
      'title': 'Community gathering',
      'eventDateTime': '2026-11-12T18:30:00',
    }, 'event-1');

    expect(event.eventDateTime, DateTime(2026, 11, 12, 18, 30));
  });

  test('normalizes empty image fields to null', () {
    final event = EventModel.fromFirestore({
      'title': 'Community gathering',
      'imageUrl': '  ',
      'imageStoragePath': '',
      'registrationLink': '  ',
    }, 'event-1');

    expect(event.imageUrl, isNull);
    expect(event.imageStoragePath, isNull);
    expect(event.registrationLink, isNull);
  });

  test('reads paid and free event prices', () {
    final paidEvent = EventModel.fromFirestore({'price': 100}, 'paid-event');
    final freeEvent = EventModel.fromFirestore({'price': 0}, 'free-event');

    expect(paidEvent.price, 100);
    expect(freeEvent.price, isNull);
  });
}
