
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class SyncStatusService {
  static const String _lastSyncKeyPrefix =
      'atlas_last_successful_sync_';

  static final StreamController<DateTime> _syncController =
  StreamController<DateTime>.broadcast();

  Stream<DateTime> get syncUpdates => _syncController.stream;

  Future<void> markSuccessfulSync({
    required String userId,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    final syncTime = DateTime.now();

    await preferences.setInt(
      '$_lastSyncKeyPrefix$userId',
      syncTime.millisecondsSinceEpoch,
    );

    _syncController.add(syncTime);
  }

  Future<DateTime?> getLastSuccessfulSync({
    required String userId,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    final timestamp = preferences.getInt(
      '$_lastSyncKeyPrefix$userId',
    );

    if (timestamp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
}
