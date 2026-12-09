
import 'package:cloud_firestore/cloud_firestore.dart';

class DestinationService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _destinations =>
      _firestore.collection('destinations');

  // Get all destinations
  Stream<List<Map<String, dynamic>>> getDestinations() {
    return _destinations.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });
  }

  // Get a single destination
  Future<Map<String, dynamic>?> getDestinationById(
      String destinationId,
      ) async {
    final document = await _destinations.doc(destinationId).get();

    if (!document.exists) {
      return null;
    }

    return {
      'id': document.id,
      ...document.data()!,
    };
  }
}
