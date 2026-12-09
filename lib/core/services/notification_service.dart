
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/notifications/data/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User must be logged in.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Future<void> createNotification({
    required String title,
    required String message,
    required String type,
    String? referenceId,
  }) async {
    await _notifications.add({
      'userId': _userId,
      'title': title,
      'message': message,
      'type': type,
      'referenceId': referenceId,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<NotificationModel>> getNotifications() {
    return _notifications
        .where('userId', isEqualTo: _userId)
        .snapshots()
        .map((snapshot) {
      final notifications = snapshot.docs
          .map(NotificationModel.fromFirestore)
          .toList();

      notifications.sort((a, b) {
        return (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000));
      });

      return notifications;
    });
  }

  Future<void> markAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({
      'isRead': true,
    });
  }

  Future<void> markAllAsRead() async {
    final snapshot = await _notifications
        .where('userId', isEqualTo: _userId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final document in snapshot.docs) {
      batch.update(document.reference, {
        'isRead': true,
      });
    }

    await batch.commit();
  }
}
