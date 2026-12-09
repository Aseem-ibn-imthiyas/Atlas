
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notification_service.dart';
import 'package:flutter/foundation.dart';

class SavedPlacesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User must be logged in.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _savedPlaces =>
      _firestore.collection('saved_places');

  // Check whether a destination is already saved
  Future<bool> isDestinationSaved(String destinationId) async {
    final documentId = '${_userId}_$destinationId';

    final document = await _savedPlaces.doc(documentId).get();

    return document.exists;
  }

  // Save a destination
  Future<void> saveDestination(String destinationId) async {
    final userId = _userId;
    final documentId = '${userId}_$destinationId';

    final existingDocument = await _savedPlaces.doc(documentId).get();

    if (existingDocument.exists) return;

    // Save favourite first.
    await _savedPlaces.doc(documentId).set({
      'userId': userId,
      'destinationId': destinationId,
      'savedAt': FieldValue.serverTimestamp(),
    });

    // Create notification separately.
    try {
      final destinationDoc = await _firestore
          .collection('destinations')
          .doc(destinationId)
          .get();

      final destinationName =
          destinationDoc.data()?['name']?.toString() ?? 'a destination';

      await NotificationService().createNotification(
        title: 'Place Added to Favourites',
        message: '$destinationName has been added to your favourite places.',
        type: 'favourite_added',
        referenceId: destinationId,
      );
    } catch (e) {
      debugPrint('Notification creation failed: $e');
    }
  }

  // Remove a saved destination
  Future<void> removeDestination(String destinationId) async {
    final documentId = '${_userId}_$destinationId';

    await _savedPlaces.doc(documentId).delete();
  }


  // Get saved destinations with their Firestore details
  Stream<List<Map<String, dynamic>>> getSavedDestinations() {
    final userId = _userId;

    return _savedPlaces
        .where('userId', isEqualTo: userId)
        .snapshots()
        .asyncMap((snapshot) async {
      final destinations = await Future.wait(
        snapshot.docs.map((savedDoc) async {
          final savedData = savedDoc.data();
          final destinationId = savedData['destinationId'] as String;

          final destinationDoc = await _firestore
              .collection('destinations')
              .doc(destinationId)
              .get();

          if (!destinationDoc.exists) {
            return null;
          }

          return {
            'id': destinationDoc.id,
            ...destinationDoc.data()!,
            'savedAt': savedData['savedAt'],
          };
        }),
      );

      final results = destinations
          .whereType<Map<String, dynamic>>()
          .toList();

      results.sort((a, b) {
        final dateA = a['savedAt'] as Timestamp?;
        final dateB = b['savedAt'] as Timestamp?;

        return (dateB?.millisecondsSinceEpoch ?? 0)
            .compareTo(dateA?.millisecondsSinceEpoch ?? 0);
      });

      return results;
    });
  }
}
