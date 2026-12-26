import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/feedback_model.dart';

class FeedbackRepository {
  final FirebaseFirestore _firestore;

  FeedbackRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _feedbackRef =>
      _firestore.collection('feedback');

  Stream<List<FeedbackModel>> watchFeedback() {
    return _feedbackRef.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => FeedbackModel.fromFirestore(doc.data(), doc.id))
          .toList(),
    );
  }

  Stream<FeedbackModel?> watchFeedbackById(String id) {
    return _feedbackRef.doc(id).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return FeedbackModel.fromFirestore(doc.data()!, doc.id);
    });
  }

  Future<void> setBookmarked(String id, bool isBookmarked) {
    return _feedbackRef.doc(id).update({'isBookmarked': isBookmarked});
  }

  Future<void> deleteFeedback(String id) {
    return _feedbackRef.doc(id).delete();
  }
}
