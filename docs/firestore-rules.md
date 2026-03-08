# Firestore Security Rules

The project includes Firestore security rules in `firestore.rules` at the project root.

## Overview

- **users**: Users can only read/write their own document.
- **listings**: Anyone can read; only authenticated users can create; only the owner (or admin) can update/delete.
- **listings/{id}/reviews**: Anyone can read; authenticated users can create; only the review author (or admin) can update/delete.

## Deployment

```bash
firebase deploy --only firestore:rules
```

Ensure you have Firebase CLI installed and are logged in (`firebase login`).

## Rule Summary

| Collection           | Read  | Create | Update/Delete           |
|----------------------|-------|--------|-------------------------|
| users/{userId}       | Owner | Owner  | Owner                   |
| listings             | All   | Auth   | Owner or admin          |
| listings/.../reviews | All   | Auth   | Author or admin         |
