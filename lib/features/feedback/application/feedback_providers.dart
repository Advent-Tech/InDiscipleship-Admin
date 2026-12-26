import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../users/data/user_repository.dart';
import '../data/feedback_repository.dart';
import '../domain/feedback_model.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return FeedbackRepository(ref.watch(firebaseFirestoreProvider));
});

final feedbackStreamProvider = StreamProvider.autoDispose<List<FeedbackModel>>((
  ref,
) {
  return ref.watch(feedbackRepositoryProvider).watchFeedback();
});

final feedbackDetailsProvider = StreamProvider.autoDispose
    .family<FeedbackModel?, String>((ref, id) {
      return ref.watch(feedbackRepositoryProvider).watchFeedbackById(id);
    });
