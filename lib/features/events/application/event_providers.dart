import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/event_repository_impl.dart';
import '../domain/event_model.dart';

final eventsStreamProvider = StreamProvider.autoDispose<List<EventModel>>((
  ref,
) {
  return ref.watch(eventRepositoryProvider).watchEvents();
});
