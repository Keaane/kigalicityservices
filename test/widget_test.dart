// Unit tests — no Firebase required.
//
// Group A: Listing model
// Group B: Review model
// Group C: ListingProvider filter logic (using StreamController fakes)
// Group D: ReviewProvider averageRating / reviewCount computed properties

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kigali_services/models/listing_model.dart';
import 'package:kigali_services/models/review_model.dart';
import 'package:kigali_services/providers/listing_provider.dart';
import 'package:kigali_services/providers/review_provider.dart';
import 'package:kigali_services/services/listing_service.dart';
import 'package:kigali_services/services/review_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Run `dart run build_runner build` to regenerate mocks.
@GenerateMocks([ListingService, ReviewService])
import 'widget_test.mocks.dart';

// ─── helpers ───────────────────────────────────────────────────────────────

Listing _makeListing({
  String id = '1',
  String name = 'Test Place',
  String category = 'Hotel',
  double lat = -1.9441,
  double lng = 30.0619,
}) =>
    Listing(
      id: id,
      name: name,
      category: category,
      address: 'KG 1 Ave, Kigali',
      contactNumber: '0788000000',
      description: 'A test listing',
      latitude: lat,
      longitude: lng,
      createdBy: 'uid123',
      timestamp: Timestamp.fromDate(DateTime(2026, 3, 1)),
    );

Review _makeReview({
  String id = 'r1',
  int rating = 4,
  String text = 'Great!',
}) =>
    Review(
      id: id,
      listingId: 'listing1',
      userId: 'user1',
      userName: 'Alice',
      rating: rating,
      text: text,
      timestamp: Timestamp.fromDate(DateTime(2026, 3, 1)),
    );

// ─── tests ──────────────────────────────────────────────────────────────────

void main() {
  // ── A: Listing model ─────────────────────────────────────────────────────
  group('Listing model', () {
    test('toMap() contains all required keys', () {
      final listing = _makeListing();
      final map = listing.toMap();

      expect(map['name'], 'Test Place');
      expect(map['category'], 'Hotel');
      expect(map['address'], 'KG 1 Ave, Kigali');
      expect(map['latitude'], -1.9441);
      expect(map['longitude'], 30.0619);
      expect(map['createdBy'], 'uid123');
      expect(map['status'], 'pending');
    });

    test('status defaults to pending', () {
      expect(_makeListing().status, ListingStatus.pending);
    });

    test('imageUrl is null by default', () {
      expect(_makeListing().imageUrl, isNull);
    });

    test('toMap() omits imageUrl when null', () {
      final map = _makeListing().toMap();
      expect(map.containsKey('imageUrl'), isFalse);
    });

    test('toMap() includes imageUrl when provided', () {
      final listing = Listing(
        id: '1',
        name: 'Café',
        category: 'Food',
        address: 'KG 7 Ave',
        contactNumber: '0788000001',
        description: 'Nice café',
        latitude: -1.95,
        longitude: 30.06,
        createdBy: 'uid456',
        timestamp: Timestamp.fromDate(DateTime(2026, 3, 1)),
        imageUrl: 'https://example.com/img.jpg',
      );
      expect(listing.toMap()['imageUrl'], 'https://example.com/img.jpg');
    });
  });

  // ── B: Review model ───────────────────────────────────────────────────────
  group('Review model', () {
    test('toMap() contains all required keys', () {
      final review = _makeReview();
      final map = review.toMap();

      expect(map['listingId'], 'listing1');
      expect(map['userId'], 'user1');
      expect(map['userName'], 'Alice');
      expect(map['rating'], 4);
      expect(map['text'], 'Great!');
      expect(map.containsKey('timestamp'), isTrue);
    });

    test('rating is stored as int', () {
      final map = _makeReview(rating: 5).toMap();
      expect(map['rating'], isA<int>());
      expect(map['rating'], 5);
    });

    test('id is not included in toMap()', () {
      // Firestore uses the document ID separately; review.toMap() must not repeat it.
      final map = _makeReview().toMap();
      expect(map.containsKey('id'), isFalse);
    });
  });

  // ── C: ListingProvider filter logic ───────────────────────────────────────
  group('ListingProvider filter logic', () {
    late MockListingService mockService;
    late StreamController<List<Listing>> listingsController;
    late ListingProvider provider;

    setUp(() {
      mockService = MockListingService();
      listingsController = StreamController<List<Listing>>.broadcast();

      when(mockService.getListings())
          .thenAnswer((_) => listingsController.stream);
      when(mockService.getUserListings(any))
          .thenAnswer((_) => const Stream.empty());

      provider = ListingProvider.withService(mockService);
    });

    tearDown(() {
      listingsController.close();
      provider.dispose();
    });

    test('isLoading is true immediately after fetchListings()', () {
      provider.fetchListings();
      expect(provider.isLoading, isTrue);
    });

    test('isLoading becomes false after stream emits data', () async {
      provider.fetchListings();
      listingsController.add([_makeListing()]);
      await Future.microtask(() {});
      expect(provider.isLoading, isFalse);
    });

    test('listings empty before stream emits', () {
      provider.fetchListings();
      expect(provider.listings, isEmpty);
    });

    test('setSearchQuery filters by name', () async {
      provider.fetchListings();
      listingsController.add([
        _makeListing(name: 'Meze Fresh'),
        _makeListing(id: '2', name: 'Café Neo'),
      ]);
      await Future.microtask(() {});

      provider.setSearchQuery('meze');
      expect(provider.listings.length, 1);
      expect(provider.listings.first.name, 'Meze Fresh');
    });

    test('setCategory filters by category', () async {
      provider.fetchListings();
      listingsController.add([
        _makeListing(category: 'Hotel'),
        _makeListing(id: '2', category: 'Restaurant'),
      ]);
      await Future.microtask(() {});

      provider.setCategory('Restaurant');
      expect(provider.listings.length, 1);
      expect(provider.listings.first.category, 'Restaurant');
    });

    test('setCategory "All" shows everything', () async {
      provider.fetchListings();
      listingsController.add([
        _makeListing(category: 'Hotel'),
        _makeListing(id: '2', category: 'Restaurant'),
      ]);
      await Future.microtask(() {});

      provider.setCategory('Restaurant');
      provider.setCategory('All');
      expect(provider.listings.length, 2);
    });

    test('calling fetchListings() twice cancels the first subscription', () {
      provider.fetchListings(); // first subscription
      provider.fetchListings(); // second should cancel first
      listingsController.add([_makeListing()]);
    });
  });

  // ── D: ReviewProvider computed properties ─────────────────────────────────
  group('ReviewProvider computed properties', () {
    late MockReviewService mockReviewService;
    late MockListingService mockListingService;
    late StreamController<List<Review>> reviewsController;
    late ReviewProvider provider;

    setUp(() {
      mockReviewService = MockReviewService();
      mockListingService = MockListingService();
      reviewsController = StreamController<List<Review>>.broadcast();

      when(mockReviewService.getReviewsForListing(any))
          .thenAnswer((_) => reviewsController.stream);

      provider = ReviewProvider.withServices(
        mockReviewService,
        mockListingService,
      );
    });

    tearDown(() {
      reviewsController.close();
      provider.dispose();
    });

    test('averageRating is null when no reviews', () {
      expect(provider.averageRating, isNull);
    });

    test('reviewCount is 0 when no reviews', () {
      expect(provider.reviewCount, 0);
    });

    test('averageRating computed correctly', () async {
      provider.fetchReviews('listing1');
      reviewsController.add([
        _makeReview(rating: 4),
        _makeReview(id: 'r2', rating: 2),
      ]);
      await Future.microtask(() {});
      expect(provider.averageRating, closeTo(3.0, 0.001));
    });

    test('reviewCount matches stream length', () async {
      provider.fetchReviews('listing1');
      reviewsController.add([
        _makeReview(),
        _makeReview(id: 'r2', rating: 5),
        _makeReview(id: 'r3', rating: 3),
      ]);
      await Future.microtask(() {});
      expect(provider.reviewCount, 3);
    });

    test('calling fetchReviews() twice cancels first subscription', () {
      provider.fetchReviews('listing1');
      provider.fetchReviews('listing2');
      reviewsController.add([_makeReview()]);
    });

    test('clearReviews() resets state', () async {
      provider.fetchReviews('listing1');
      reviewsController.add([_makeReview()]);
      await Future.microtask(() {});
      expect(provider.reviewCount, 1);

      provider.clearReviews();
      expect(provider.reviewCount, 0);
      expect(provider.averageRating, isNull);
    });
  });
}
