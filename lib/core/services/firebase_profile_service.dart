
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user's Firestore document.
  Future<Map<String, dynamic>> getProfile() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists) {
      final profile = {
        'uid': user.uid,
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'username': '',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await doc.reference.set(profile);

      return {
        ...profile,
        'createdAt': user.metadata.creationTime,
      };
    }

    return doc.data()!;
  }

  // Save profile changes.
  Future<void> updateProfile({
    required String fullName,
    required String username,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    await user.updateDisplayName(fullName.trim());

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'fullName': fullName.trim(),
      'email': user.email ?? '',
      'username': username.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
