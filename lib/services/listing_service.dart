import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listing_model.dart';

class ListingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'listings';

  Stream<List<Listing>> getListings() {
    return _firestore
        .collection(collection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Listing.fromFirestore(doc)).toList());
  }

  Stream<List<Listing>> getUserListings(String uid) {
    return _firestore
        .collection(collection)
        .where('createdBy', isEqualTo: uid)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Listing.fromFirestore(doc)).toList());
  }

  Future<String?> createListing(Listing listing) async {
    try {
      await _firestore.collection(collection).add(listing.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateListing(Listing listing) async {
    try {
      final data = listing.toMap();
      if (listing.averageRating != null) data['averageRating'] = listing.averageRating;
      if (listing.reviewCount != null) data['reviewCount'] = listing.reviewCount;
      if (listing.imageUrl != null) data['imageUrl'] = listing.imageUrl;
      await _firestore
          .collection(collection)
          .doc(listing.id)
          .update(data);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateListingRating(
    String listingId, {
    required double averageRating,
    required int reviewCount,
  }) async {
    try {
      await _firestore.collection(collection).doc(listingId).update({
        'averageRating': averageRating,
        'reviewCount': reviewCount,
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteListing(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}