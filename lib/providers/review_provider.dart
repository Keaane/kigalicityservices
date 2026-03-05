import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/listing_service.dart';
import '../services/review_service.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewService _reviewService;
  final ListingService _listingService;

  ReviewProvider()
      : _reviewService = ReviewService(),
        _listingService = ListingService();

  // For testing
  ReviewProvider.withServices(this._reviewService, this._listingService);

  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<Review>>? _reviewsSubscription;

  List<Review> get reviews => List.unmodifiable(_reviews);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double? get averageRating {
    if (_reviews.isEmpty) return null;
    final sum = _reviews.fold<double>(0, (s, r) => s + r.rating);
    return sum / _reviews.length;
  }

  int get reviewCount => _reviews.length;

  void fetchReviews(String listingId) {
    _reviewsSubscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _reviewsSubscription = _reviewService.getReviewsForListing(listingId).listen(
      (reviews) {
        _reviews = reviews;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _reviewsSubscription?.cancel();
    super.dispose();
  }

  void clearReviews() {
    _reviews = [];
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> addReview({
    required String listingId,
    required String userId,
    required String userName,
    required int rating,
    required String text,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final review = Review(
      id: '',
      listingId: listingId,
      userId: userId,
      userName: userName,
      rating: rating,
      text: text,
      timestamp: Timestamp.now(),
    );

    final error = await _reviewService.createReview(review);

    _isLoading = false;
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    final newCount = _reviews.length + 1;
    final newSum = _reviews.fold<double>(0, (s, r) => s + r.rating) + rating;
    await _listingService.updateListingRating(
      listingId,
      averageRating: newSum / newCount,
      reviewCount: newCount,
    );
    notifyListeners();
    return true;
  }

  Future<void> _updateListingRating(String listingId) async {
    if (_reviews.isEmpty) return;
    final avg = _reviews.fold<double>(0, (s, r) => s + r.rating) /
        _reviews.length;
    await _listingService.updateListingRating(
      listingId,
      averageRating: avg,
      reviewCount: _reviews.length,
    );
  }

  Future<bool> updateReview(Review review) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final error = await _reviewService.updateReview(review);

    _isLoading = false;
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    _updateListingRating(review.listingId);
    notifyListeners();
    return true;
  }

  Future<bool> deleteReview(String listingId, String reviewId) async {
    final error = await _reviewService.deleteReview(listingId, reviewId);
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    final remaining = _reviews.where((r) => r.id != reviewId).toList();
    if (remaining.isEmpty) {
      await _listingService.updateListingRating(
        listingId,
        averageRating: 0,
        reviewCount: 0,
      );
    } else {
      final avg = remaining.fold<double>(0, (s, r) => s + r.rating) / remaining.length;
      await _listingService.updateListingRating(
        listingId,
        averageRating: avg,
        reviewCount: remaining.length,
      );
    }
    notifyListeners();
    return true;
  }
}
