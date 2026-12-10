
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'notification_service.dart';
import 'sync_status_service.dart';

class TripService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final SyncStatusService _syncStatusService = SyncStatusService();

  CollectionReference<Map<String, dynamic>> get _tripsCollection =>
      _firestore.collection('trips');

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in to manage your trips.');
    }

    return user.uid;
  }

  // RECORD SUCCESSFUL SERVER SYNCHRONIZATION
  Future<void> _recordSuccessfulSync() async {
    try {
      await _syncStatusService.markSuccessfulSync(
        userId: _userId,
      );
    } catch (e) {
      debugPrint('Sync timestamp update failed: $e');
    }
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
    final userId = _userId;
    final document = _tripsCollection.doc();

    final tripData = {
      'userId': userId,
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

    // Start the Firestore write.
    // Firestore queues it locally when offline.
    document.set(tripData).then((_) async {
      await _recordSuccessfulSync();

      try {
        await NotificationService().createNotification(
          title: 'Trip Created Successfully',
          message:
          'Your trip to $destination has been created successfully.',
          type: 'trip_created',
          referenceId: document.id,
        );
      } catch (e) {
        debugPrint('Trip notification creation failed: $e');
      }
    }).catchError((error) {
      debugPrint('Trip creation synchronization failed: $error');
    });

    // Return immediately without waiting for server synchronization.
    return document.id;
  }


  // GET ALL USER TRIPS
  Future<List<Map<String, dynamic>>> getTrips() async {
    final snapshot = await _tripsCollection
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .get();

    // Only record server-confirmed reads.
    if (!snapshot.metadata.isFromCache &&
        !snapshot.metadata.hasPendingWrites) {
      await _recordSuccessfulSync();
    }

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }



  // LISTEN TO ALL USER TRIPS (REAL-TIME + OFFLINE)
  Stream<List<Map<String, dynamic>>> watchTrips() {
    return _tripsCollection
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });
  }


  // GET SINGLE TRIP
  Future<Map<String, dynamic>?> getTrip(String tripId) async {
    final document = await _tripsCollection.doc(tripId).get();

    // Only record server-confirmed reads.
    if (!document.metadata.isFromCache &&
        !document.metadata.hasPendingWrites) {
      await _recordSuccessfulSync();
    }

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
    final userId = _userId;

    // Read from the local cache so this check works offline.
    final snapshot = await document.get(
      const GetOptions(source: Source.cache),
    );

    if (!snapshot.exists || snapshot.data()?['userId'] != userId) {
      throw Exception('Trip not found or access denied.');
    }

    final destination =
        updates['destination']?.toString() ??
            snapshot.data()?['destination']?.toString() ??
            'your destination';

    // Start the update without waiting for server acknowledgement.
    document.update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    }).then((_) async {
      await _recordSuccessfulSync();

      // Create notification after successful server synchronization.
      try {
        await NotificationService().createNotification(
          title: 'Trip Updated Successfully',
          message: 'Your trip to $destination has been updated successfully.',
          type: 'trip_updated',
          referenceId: tripId,
        );
      } catch (e) {
        debugPrint('Trip update notification creation failed: $e');
      }
    }).catchError((error) {
      debugPrint('Trip update synchronization failed: $error');
    });

    // Return immediately while Firestore synchronizes in the background.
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

    await _recordSuccessfulSync();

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

    await _recordSuccessfulSync();
  }
}
