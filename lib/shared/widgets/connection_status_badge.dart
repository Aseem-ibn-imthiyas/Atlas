
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
/*import 'package:atlas/l10n/app_localizations.dart';*/
import 'package:atlas/core/services/sync_status_service.dart';

class ConnectionStatusBadge extends StatefulWidget {
  const ConnectionStatusBadge({super.key});

  @override
  State<ConnectionStatusBadge> createState() =>
      _ConnectionStatusBadgeState();
}

class _ConnectionStatusBadgeState
    extends State<ConnectionStatusBadge> {
  bool _isOnline = true;
  DateTime? _lastSyncedAt;

  StreamSubscription<InternetStatus>? _connectionSubscription;
  StreamSubscription<DateTime>? _syncSubscription;
  StreamSubscription<User?>? _authSubscription;

  final SyncStatusService _syncStatusService =
  SyncStatusService();

  @override
  void initState() {
    super.initState();

    _checkConnection();
    _loadLastSync();

    _connectionSubscription =
        InternetConnection().onStatusChange.listen((status) {
          if (!mounted) return;

          setState(() {
            _isOnline = status == InternetStatus.connected;
          });

          if (_isOnline) {
            _loadLastSync();
          }
        });

    _syncSubscription =
        _syncStatusService.syncUpdates.listen((syncTime) {
          if (!mounted) return;

          setState(() {
            _lastSyncedAt = syncTime;
          });
        });

    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((user) {
          _loadLastSync();
        });
  }

  Future<void> _checkConnection() async {
    final isConnected =
    await InternetConnection().hasInternetAccess;

    if (!mounted) return;

    setState(() {
      _isOnline = isConnected;
    });
  }

  Future<void> _loadLastSync() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _lastSyncedAt = null;
      });

      return;
    }

    final lastSync = await _syncStatusService
        .getLastSuccessfulSync(userId: user.uid);

    if (!mounted) return;

    setState(() {
      _lastSyncedAt = lastSync;
    });
  }

  String _formatLastSync(DateTime lastSync) {
    final difference = DateTime.now().difference(lastSync);

    if (difference.inSeconds < 60) {
      return 'Last synced: just now';
    }

    if (difference.inMinutes < 60) {
      return 'Last synced: ${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return 'Last synced: ${difference.inHours} hr ago';
    }

    if (difference.inDays < 30) {
      return 'Last synced: ${difference.inDays} days ago';
    }

    return 'Last synced: ${lastSync.day}/${lastSync.month}/${lastSync.year}';
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    _syncSubscription?.cancel();
    _authSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final statusColor = _isOnline
        ? const Color(0xFF41AE7E)
        : const Color(0xFFE05A5A);

    final secondaryText = isDark
        ? Colors.white70
        : const Color(0xFF52636A);

    final syncText = _isOnline
        ? 'Synced'
        : _lastSyncedAt != null
        ? _formatLastSync(_lastSyncedAt!)
        : 'Not synced yet';

    final syncColor = _isOnline
        ? const Color(0xFF287B52)
        : secondaryText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1B2A32)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color(0xFF344750)
              : const Color(0xFFE5EEEE),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.circle,
            color: statusColor,
            size: 9,
          ),
          const SizedBox(width: 7),
          Text(
            _isOnline ? 'Online' : 'Offline',
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),

          Icon(
            _isOnline
                ? Icons.cloud_done_outlined
                : Icons.cloud_off_outlined,
            color: syncColor,
            size: 15,
          ),

          const SizedBox(width: 5),

          Text(
            syncText,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: syncColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
