
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:atlas/core/services/firebase_profile_service.dart';

// Firebase profile service provider.
final firebaseProfileServiceProvider =
Provider<FirebaseProfileService>((ref) {
  return FirebaseProfileService();
});

// Current user's profile provider.
final userProfileProvider =
FutureProvider<Map<String, dynamic>>((ref) async {
  final profileService = ref.watch(firebaseProfileServiceProvider);

  return profileService.getProfile();
});
