import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../users/data/user_repository.dart';
import '../domain/event_model.dart';
import 'event_repository.dart';

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(
    ref.watch(firebaseFirestoreProvider),
    storage: FirebaseStorage.instance,
  );
});

class EventRepositoryImpl implements EventRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  EventRepositoryImpl(this._firestore, {FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _eventsRef =>
      _firestore.collection('events');

  @override
  Stream<List<EventModel>> watchEvents() {
    return _eventsRef
        .orderBy('eventDateTime')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => EventModel.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Future<void> saveEvent(
    EventModel event, {
    Uint8List? imageBytes,
    String? imageContentType,
    bool removeImage = false,
  }) async {
    final docRef = event.id.isEmpty
        ? _eventsRef.doc()
        : _eventsRef.doc(event.id);

    var imageUrl = removeImage ? null : event.imageUrl;
    var imageStoragePath = removeImage ? null : event.imageStoragePath;

    String? newImageStoragePath;

    // STEP 1: Upload image if selected
    if (imageBytes != null) {
      if (imageBytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      final contentType = imageContentType;

      if (contentType == null || !contentType.startsWith('image/')) {
        throw Exception('Invalid image content type: $imageContentType');
      }

      newImageStoragePath = 'events/${docRef.id}/${const Uuid().v4()}';

      final imageRef = _storage.ref().child(newImageStoragePath);

      try {
        debugPrint('EVENT: Starting image upload...');
        debugPrint('EVENT: Storage path: $newImageStoragePath');
        debugPrint('EVENT: Image size: ${imageBytes.length} bytes');
        debugPrint('EVENT: Content type: $contentType');

        final uploadTask = imageRef.putData(
          imageBytes,
          SettableMetadata(contentType: contentType),
        );

        uploadTask.snapshotEvents.listen((snapshot) {
          final progress = snapshot.totalBytes == 0
              ? 0
              : snapshot.bytesTransferred / snapshot.totalBytes;

          debugPrint(
            'EVENT: Upload progress: ${(progress * 100).toStringAsFixed(1)}%',
          );
        });

        await uploadTask;

        debugPrint('EVENT: Image uploaded successfully.');

        imageUrl = await imageRef.getDownloadURL();

        debugPrint('EVENT: Download URL generated.');

        imageStoragePath = newImageStoragePath;
      } catch (error, stackTrace) {
        debugPrint('EVENT IMAGE UPLOAD ERROR: $error');
        debugPrint(stackTrace as String?);

        // Best-effort cleanup. Never hide the original error.
        try {
          await imageRef.delete();
        } catch (cleanupError) {
          debugPrint('EVENT IMAGE CLEANUP ERROR: $cleanupError');
        }

        rethrow;
      }
    }

    // STEP 2: Save event in Firestore
    final savedEvent = EventModel(
      id: docRef.id,
      title: event.title,
      eventDateTime: event.eventDateTime,
      location: event.location,
      notes: event.notes,
      price: event.price,
      registrationLink: event.registrationLink,
      imageUrl: imageUrl,
      imageStoragePath: imageStoragePath,
      createdAt: event.createdAt,
      updatedAt: DateTime.now(),
    );

    try {
      debugPrint('EVENT: Saving event to Firestore...');

      await docRef.set({
        ...savedEvent.toFirestore(),
        if (event.createdAt == null) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('EVENT: Firestore save successful.');
    } catch (error) {
      debugPrint('EVENT FIRESTORE ERROR: $error');

      if (newImageStoragePath != null) {
        try {
          await _storage.ref().child(newImageStoragePath).delete();
        } catch (cleanupError) {
          debugPrint('EVENT CLEANUP ERROR: $cleanupError');
        }
      }

      rethrow;
    }

    // STEP 3: Delete previous image after successful update
    if (removeImage ||
        (newImageStoragePath != null &&
            (event.imageStoragePath != imageStoragePath ||
                event.imageUrl != imageUrl))) {
      final previousImage = _imageReference(
        storagePath: event.imageStoragePath,
        imageUrl: event.imageUrl,
      );
      if (previousImage != null) {
        try {
          await previousImage.delete();
          debugPrint('EVENT: Previous image deleted.');
        } catch (error) {
          throw StateError(
            'Event was saved, but its previous image could not be removed from storage: $error',
          );
        }
      }
    }


  }

  @override
  Future<void> deleteEvent(EventModel event) async {
    await _eventsRef.doc(event.id).delete();
    final image = _imageReference(
      storagePath: event.imageStoragePath,
      imageUrl: event.imageUrl,
    );
    if (image != null) {
      try {
        await image.delete();
      } catch (error) {
        throw StateError(
          'Event was deleted, but its cover image could not be removed: $error',
        );
      }
    }
  }

  Reference? _imageReference({String? storagePath, String? imageUrl}) {
    final location = storagePath?.trim().isNotEmpty == true
        ? storagePath!.trim()
        : imageUrl?.trim();
    if (location == null || location.isEmpty) return null;

    return location.startsWith('gs://') ||
            location.startsWith('https://') ||
            location.startsWith('http://')
        ? _storage.refFromURL(location)
        : _storage.ref(location);
  }
}
