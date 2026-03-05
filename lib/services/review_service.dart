import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Review>> getReviewsForListing(String listingId) {
    return _firestore
        .collection('listings')
        .doc(listingId)
        .collection('reviews')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromFirestore(doc)).toList());
  }

  Future<String?> createReview(Review review) async {
    try {
      await _firestore
          .collection('listings')
          .doc(review.listingId)
          .collection('reviews')
          .add(review.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateReview(Review review) async {
    try {
      await _firestore
          .collection('listings')
          .doc(review.listingId)
          .collection('reviews')
          .doc(review.id)
          .update(review.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteReview(String listingId, String reviewId) async {
    try {
      await _firestore
          .collection('listings')
          .doc(listingId)
          .collection('reviews')
          .doc(reviewId)
          .delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<double?> getAverageRating(String listingId) async {
    try {
      final snapshot = await _firestore
          .collection('listings')
          .doc(listingId)
          .collection('reviews')
          .get();

      if (snapshot.docs.isEmpty) return null;

      double sum = 0;
      for (final doc in snapshot.docs) {
        sum += (doc.data()['rating'] ?? 0).toDouble();
      }
      return sum / snapshot.docs.length;
    } catch (e) {
      return null;
    }
  }
}
