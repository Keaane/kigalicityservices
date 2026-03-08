# Kigali City Services

Flutter app for discovering and sharing local services in Kigali, Rwanda.

## Features

- **Authentication**: Firebase Auth with email verification
- **Interactive Map**: OpenStreetMap with location markers
- **Directory**: Browse by category (Hospital, Police Station, Library, Restaurant, Café, Park, Tourist Attraction, Pharmacy, Utility Office) with search
- **Listings**: Create, edit, delete service listings; image upload via Firebase Storage
- **Reviews**: Add, edit, delete reviews with ratings; aggregate shown on listings
- **Settings**: Personal info, password change, privacy/security, dark/light theme
- **Cross-Platform**: iOS, Android, Web, Desktop

## Firestore Structure

```
users/{userId}
  name, email, uid, createdAt

listings/{listingId}
  name, category, address, contactNumber, description,
  latitude, longitude, createdBy, timestamp, status (pending|approved),
  averageRating?, reviewCount?, imageUrl?

listings/{listingId}/reviews/{reviewId}
  listingId, userId, userName, rating, text, timestamp
```

- `users`: One doc per user; read/write only by owner
- `listings`: Public read; create when authenticated; update/delete by creator or admin
- `reviews`: Subcollection under each listing; public read; create when authenticated; update/delete by author or admin

## State Management

**Provider** with `ChangeNotifier`:

| Provider | Role |
|----------|------|
| `AuthProvider` | Auth state, sign in/up/out, profile, password |
| `ListingProvider` | All listings, user listings, search/filter, CRUD |
| `ReviewProvider` | Reviews per listing, ratings, CRUD |

Services (`AuthService`, `ListingService`, `ReviewService`, `StorageService`) perform Firestore/Auth operations. Providers subscribe to Firestore streams via `.snapshots()` for real-time sync and call `notifyListeners()` after state changes.

## Getting Started

1. Flutter 3.x, Dart 3.x
2. `flutter pub get`
3. Firebase: `dart pub global activate flutterfire_cli` then `flutterfire configure`
4. Enable Auth (Email/Password) and Firestore in Firebase Console
5. `flutter run`

Deploy rules: `firebase deploy --only firestore:rules`
