import 'package:cloud_firestore/cloud_firestore.dart';

enum ListingStatus { pending, approved }

class Listing {
  final String id;
  final String name;
  final String category;
  final String address;
  final String contactNumber;
  final String description;
  final double latitude;
  final double longitude;
  final String createdBy;
  final Timestamp timestamp;
  final double? averageRating;
  final int? reviewCount;
  final ListingStatus status;
  final String? imageUrl;

  Listing({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.contactNumber,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.createdBy,
    required this.timestamp,
    this.averageRating,
    this.reviewCount,
    this.status = ListingStatus.pending,
    this.imageUrl,
  });

  factory Listing.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    final statusStr = data['status'] as String? ?? 'pending';
    final status = statusStr == 'approved'
        ? ListingStatus.approved
        : ListingStatus.pending;
    return Listing(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      address: data['address'] ?? '',
      contactNumber: data['contactNumber'] ?? '',
      description: data['description'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      createdBy: data['createdBy'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
      averageRating: (data['averageRating'] as num?)?.toDouble(),
      reviewCount: data['reviewCount'] as int?,
      status: status,
      imageUrl: data['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'address': address,
      'contactNumber': contactNumber,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'createdBy': createdBy,
      'timestamp': timestamp,
      'status': status == ListingStatus.approved ? 'approved' : 'pending',
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }
}