import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String listingId;
  final String userId;
  final String userName;
  final int rating;
  final String text;
  final Timestamp timestamp;

  Review({
    required this.id,
    required this.listingId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.text,
    required this.timestamp,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map;
    return Review(
      id: doc.id,
      listingId: data['listingId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      rating: (data['rating'] ?? 0) as int,
      text: data['text'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'text': text,
      'timestamp': timestamp,
    };
  }
}
