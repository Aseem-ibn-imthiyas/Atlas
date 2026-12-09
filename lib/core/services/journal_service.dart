
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notification_service.dart';
import 'package:flutter/foundation.dart';

class JournalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _journalCollection =>
      _firestore.collection('journal_entries');

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in to manage your journal entries.');
    }

    return user.uid;
  }

  // CREATE JOURNAL ENTRY
  Future<String> createJournalEntry({
    required String tripId,
    required String tripName,
    required String title,
    required String description,
    required DateTime journalDate,
    required String location,
    required List<String> tags,
    required String coverImage,
  }) async {
    final journalData = {
      'userId': _userId,
      'tripId': tripId,
      'tripName': tripName,
      'title': title.trim(),
      'description': description.trim(),
      'journalDate': Timestamp.fromDate(journalDate),
      'location': location.trim(),
      'tags': tags,
      'coverImage': coverImage,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': null,
    };

    final document = await _journalCollection.add(journalData);

    // Create notification after successful journal creation.
    try {
      await NotificationService().createNotification(
        title: 'Journal Created Successfully',
        message: 'Your journal entry "${title.trim()}" has been created successfully.',
        type: 'journal_created',
        referenceId: document.id,
      );
    } catch (e) {
      debugPrint('Journal creation notification failed: $e');
    }

    return document.id;
  }


  // GET ALL USER JOURNAL ENTRIES
  Future<List<Map<String, dynamic>>> getJournalEntries() async {
    final snapshot = await _journalCollection
        .where('userId', isEqualTo: _userId)
        .orderBy('journalDate', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // GET JOURNAL ENTRIES FOR A TRIP
  Future<List<Map<String, dynamic>>> getJournalEntriesByTrip(
      String tripId,
      ) async {
    final snapshot = await _journalCollection
        .where('userId', isEqualTo: _userId)
        .where('tripId', isEqualTo: tripId)
        .orderBy('journalDate', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // GET SINGLE JOURNAL ENTRY
  Future<Map<String, dynamic>?> getJournalEntry(
      String journalId,
      ) async {
    final document = await _journalCollection.doc(journalId).get();

    if (!document.exists) return null;

    final data = document.data()!;

    if (data['userId'] != _userId) {
      throw Exception('You do not have permission to access this journal entry.');
    }

    return {
      'id': document.id,
      ...data,
    };
  }

  // UPDATE JOURNAL ENTRY
  Future<void> updateJournalEntry({
    required String journalId,
    required Map<String, dynamic> updates,
  }) async {
    final document = _journalCollection.doc(journalId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Journal entry not found or access denied.');
    }

    await document.update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    try {
      final title = updates['title']?.toString() ??
          snapshot.data()?['title']?.toString() ??
          'your journal entry';

      await NotificationService().createNotification(
        title: 'Journal Updated Successfully',
        message: 'Your journal entry "$title" has been updated successfully.',
        type: 'journal_updated',
        referenceId: journalId,
      );
    } catch (e) {
      debugPrint('Journal update notification failed: $e');
    }
  }

  // DELETE JOURNAL ENTRY
  Future<void> deleteJournalEntry(String journalId) async {
    final document = _journalCollection.doc(journalId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['userId'] != _userId) {
      throw Exception('Journal entry not found or access denied.');
    }

    final title = snapshot.data()?['title']?.toString() ??
        'your journal entry';

    await document.delete();

    try {
      await NotificationService().createNotification(
        title: 'Journal Deleted Successfully',
        message: 'Your journal entry "$title" has been deleted successfully.',
        type: 'journal_deleted',
        referenceId: journalId,
      );
    } catch (e) {
      debugPrint('Journal deletion notification failed: $e');
    }
  }
}
