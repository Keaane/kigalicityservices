import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<String?> signUp(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      await user?.updateProfile(displayName: name);
      await user?.sendEmailVerification();

      await _firestore.collection('users').doc(user?.uid).set({
        'name': name,
        'email': email,
        'uid': user?.uid,
        'createdAt': Timestamp.now(),
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!result.user!.emailVerified) {
        await _auth.signOut();
        return 'Please verify your email before logging in.';
      }

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<String?> updateProfile({String? displayName, String? photoURL}) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return 'User not authenticated';

      if (displayName != null) await user.updateDisplayName(displayName);
      if (photoURL != null) await user.updatePhotoURL(photoURL);

      if (displayName != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'name': displayName,
        });
      }

      await user.reload();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updatePassword(String currentPassword, String newPassword) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return 'User not authenticated';

      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteAccount(String password) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return 'User not authenticated';

      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);

      await _firestore.collection('users').doc(user.uid).delete();

      QuerySnapshot listings = await _firestore
          .collection('listings')
          .where('createdBy', isEqualTo: user.uid)
          .get();

      for (DocumentSnapshot doc in listings.docs) {
        await doc.reference.delete();
      }

      await user.delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> resendVerificationEmail() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return 'No user signed in';
      await user.sendEmailVerification();
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}