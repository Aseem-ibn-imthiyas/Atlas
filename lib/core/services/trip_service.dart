
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notification_service.dart';
import 'package:flutter/foundation.dart';

class TripService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _tripsCollection =>
      _firestore.collection('trips');

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in to manage your trips.');
    }

    return user.uid;
  }

  // CREATE TRIP
  Future<String> createTrip({
    required String tripName,
    required String destination,
    required String destinationDistrict,
    required DateTime startDate,
    required DateTime endDate,
    required String description,
    required String tripType,
    required String travellingWith,
    required String notes,
    String coverImage = '',
    bool isSaved = false,
  }) async {
    final tripData = {
      'userId': _userId,
      'tripName': tripName.trim(),
      'destination': destination,
      'destinationDistrict': destinationDistrict,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'description': description.trim(),
      'tripType': tripType,
      'travellingWith': travellingWith,
      'notes': notes.trim(),
      'coverImage': coverImage,
      'isSaved': isSaved,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': null,
    };

    final document = await _tripsCollection.add(tripData);

// Create notification after successful trip creation.
    try {
      await NotificationService().createNotification(
        title: 'Trip Created Successfully',
        message: 'Your trip to $destination has been created successfully.',
        type: 'trip_created',
        referenceId: document.id,
      );
    } catch (e) {
      debugPrint('Trip notification creation failed: $e');
    }

    return document.id;
  }

  // GET ALL USER TRIPS
  Future<List<Map<String, dynamic>>> getTrips() async {
    final snapshot = await _tripsCollection
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // GET SINGLE TRIP
  Future<Map<String, dynamic>?> getTrip(String tripId) async {
    final document = await _tripsCollection.doc(tripId).get();

    if (!document.exists) return null;

    final data = document.data()!;

    if (data['userId'] != _userId) {
      throw Exception('You do not have permission to access this trip.');
    }

    return {
      'id': document.id,
      ...data,
    };
  }

  // UPDATE TRIP
  Future<void> updateTrip({
    required String tripId,
    required Map<String, dynamic> updates,
  }) async {
    final document = _tripsCollection.doc(tripId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Trip not found or access denied.');
    }

    await document.update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Create notification after successful trip update.
    try {
      final destination =
          updates['destination']?.toString() ??
              snapshot.data()?['destination']?.toString() ??
              'your destination';

      await NotificationService().createNotification(
        title: 'Trip Updated Successfully',
        message: 'Your trip to $destination has been updated successfully.',
        type: 'trip_updated',
        referenceId: tripId,
      );
    } catch (e) {
      debugPrint('Trip update notification creation failed: $e');
    }
  }

  // DELETE TRIP
  Future<void> deleteTrip(String tripId) async {
    final document = _tripsCollection.doc(tripId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Trip not found or access denied.');
    }

    final destination =
        snapshot.data()?['destination']?.toString() ?? 'your destination';

    // Delete the trip first.
    await document.delete();

    // Create notification after successful deletion.
    try {
      await NotificationService().createNotification(
        title: 'Trip Deleted Successfully',
        message: 'Your trip to $destination has been deleted successfully.',
        type: 'trip_deleted',
        referenceId: tripId,
      );
    } catch (e) {
      debugPrint('Trip deletion notification creation failed: $e');
    }
  }

  // SAVE / UNSAVE TRIP
  Future<void> toggleSavedTrip({
    required String tripId,
    required bool isSaved,
  }) async {
    final document = _tripsCollection.doc(tripId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Trip not found or access denied.');
    }

    await document.update({
      'isSaved': isSaved,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
