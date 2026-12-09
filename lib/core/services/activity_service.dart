
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ActivityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _activitiesCollection =>
      _firestore.collection('activities');

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in to manage activities.');
    }

    return user.uid;
  }

  Future<String> addActivity({
    required String tripId,
    required int day,
    required String name,
    required String category,
    required String location,
    required String startTime,
    required String endTime,
    required String description,
    required double cost,
    String notes = '',
  }) async {
    final document = await _activitiesCollection.add({
      'tripId': tripId,
      'userId': _userId,
      'day': day,
      'name': name.trim(),
      'category': category,
      'location': location.trim(),
      'startTime': startTime,
      'endTime': endTime,
      'description': description.trim(),
      'cost': cost,
      'notes': notes.trim(),
      'status': 'Planned',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': null,
    });

    return document.id;
  }

  Future<List<Map<String, dynamic>>> getActivities(String tripId) async {
    final snapshot = await _activitiesCollection
        .where('tripId', isEqualTo: tripId)
        .where('userId', isEqualTo: _userId)
        .get();

    return snapshot.docs.map((doc) {
      return {'id': doc.id, ...doc.data()};
    }).toList();
  }

  Future<Map<String, dynamic>> getActivity(String activityId) async {
    final document = await _activitiesCollection.doc(activityId).get();

    if (!document.exists || document.data()?['userId'] != _userId) {
      throw Exception('Activity not found or access denied.');
    }

    return {
      'id': document.id,
      ...document.data()!,
    };
  }

  Future<void> updateActivity({
    required String activityId,
    required Map<String, dynamic> updates,
  }) async {
    final document = _activitiesCollection.doc(activityId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Activity not found or access denied.');
    }

    await document.update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteActivity(String activityId) async {
    final document = _activitiesCollection.doc(activityId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Activity not found or access denied.');
    }

    await document.delete();
  }
}
