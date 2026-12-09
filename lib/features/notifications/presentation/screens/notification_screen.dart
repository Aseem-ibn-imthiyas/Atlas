
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/theme_provider.dart';
import '../../../../core/services/notification_service.dart';
import '../../data/notification_model.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState
    extends ConsumerState<NotificationScreen> {
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _teal = Color(0xFF20AFAF);
  static const Color _navy = Color(0xFF173B4A);
  static const Color _muted = Color(0xFF888888);

  final NotificationService _notificationService =
  NotificationService();

  bool get _isDarkMode => ref.read(themeProvider);

  Color get _cardBackground => _isDarkMode
      ? const Color(0xFF1B2A32)
      : Colors.white;

  Color get _unreadBackground => _isDarkMode
      ? const Color(0xFF203B43)
      : const Color(0xFFEFFFFF);

  Color get _primaryText => _isDarkMode
      ? const Color(0xFFF1F5F6)
      : _navy;

  Color get _secondaryText => _isDarkMode
      ? const Color(0xFFB0BEC5)
      : const Color(0xFF777777);

  Color get _borderColor => _isDarkMode
      ? const Color(0xFF344750)
      : const Color(0xFFEDF3F3);

  Color get _sectionText => _isDarkMode
      ? const Color(0xFFDCE7EA)
      : _navy;

  Future<void> _markAllAsRead() async {
    try {
      await _notificationService.markAllAsRead();
    } catch (e) {
      debugPrint('Mark all notifications as read failed: $e');
    }
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    if (notification.isRead) return;

    try {
      await _notificationService.markAsRead(notification.id);
    } catch (e) {
      debugPrint('Mark notification as read failed: $e');
    }
  }

  String _getCategory(DateTime? date) {
    if (date == null) return 'Earlier';

    final now = DateTime.now();
    final notificationDate = date.toLocal();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(
      notificationDate.year,
      notificationDate.month,
      notificationDate.day,
    );

    if (dateOnly == today) return 'Today';
    if (dateOnly == yesterday) return 'Yesterday';

    return 'Earlier';
  }

  String _getTime(DateTime? date) {
    if (date == null) return 'Just now';

    final difference = DateTime.now().difference(date.toLocal());

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    return '${difference.inDays} days ago';
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'trip_created':
        return Icons.luggage_rounded;
      case 'trip_updated':
        return Icons.event_available_rounded;
      case 'trip_deleted':
        return Icons.delete_outline_rounded;
      case 'journal_created':
        return Icons.bookmark_rounded;
      case 'journal_updated':
        return Icons.edit_note_rounded;
      case 'journal_deleted':
        return Icons.delete_outline_rounded;
      case 'favourite_added':
        return Icons.favorite_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'trip_created':
        return const Color(0xFF38C6C7);
      case 'trip_updated':
        return const Color(0xFF7C83D8);
      case 'trip_deleted':
        return const Color(0xFFE57373);
      case 'journal_created':
        return const Color(0xFFE5A34B);
      case 'journal_updated':
        return const Color(0xFF41AE7E);
      case 'journal_deleted':
        return const Color(0xFFE57373);
      case 'favourite_added':
        return const Color(0xFFE879A5);
      default:
        return _teal;
    }
  }

  Widget _buildHeader(int unreadCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: Icon(
                Icons.arrow_back,
                color: _primaryText,
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Notifications',
                style: TextStyle(
                  color: _primaryText,
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            if (unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _turquoise.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$unreadCount New',
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'Stay updated on your travel activities',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 25),
      child: Text(
        title,
        style: TextStyle(
          color: _sectionText,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
      NotificationModel notification,
      ) {
    final color = _getNotificationColor(notification.type);

    return GestureDetector(
      onTap: () => _markAsRead(notification),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: notification.isRead
              ? _cardBackground
              : _unreadBackground,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: notification.isRead
                ? _borderColor
                : _turquoise.withValues(alpha: 0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: _navy.withValues(
                alpha: _isDarkMode ? 0.12 : 0.035,
              ),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _getNotificationIcon(notification.type),
                color: color,
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            color: _primaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(
                            top: 5,
                            left: 6,
                          ),
                          decoration: const BoxDecoration(
                            color: _turquoise,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    notification.message,
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    _getTime(notification.createdAt),
                    style: TextStyle(
                      color: _isDarkMode
                          ? const Color(0xFF8FA3AC)
                          : _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSection(
      String title,
      List<NotificationModel> notifications,
      ) {
    final items = notifications
        .where(
          (notification) =>
      _getCategory(notification.createdAt) == title,
    )
        .toList();

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        ...items.map(_buildNotificationCard),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 110),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: _turquoise.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: _teal,
                size: 43,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'You’re All Caught Up!',
              style: TextStyle(
                color: _primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You have no notifications at the moment.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _secondaryText,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: isDarkMode
            ? const Color(0xFF101C22)
            : const Color(0xFFF7FCFC),
        statusBarIconBrightness:
        isDarkMode ? Brightness.light : Brightness.dark,
        statusBarBrightness:
        isDarkMode ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: isDarkMode
            ? const Color(0xFF101C22)
            : const Color(0xFFF7FCFC),
        body: SafeArea(
          child: StreamBuilder<List<NotificationModel>>(
            stream: _notificationService.getNotifications(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Could not load notifications.\nPlease try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _secondaryText,
                    ),
                  ),
                );
              }

              if (snapshot.connectionState ==
                  ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: _turquoise,
                  ),
                );
              }

              final notifications =
                  snapshot.data ?? <NotificationModel>[];

              final unreadCount = notifications
                  .where((notification) => !notification.isRead)
                  .length;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  35, 32, 35, 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(unreadCount),
                    const SizedBox(height: 24),
                    if (notifications.isEmpty)
                      _buildEmptyState()
                    else ...[
                      if (unreadCount > 0)
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _markAllAsRead,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                              child: Text(
                                'Mark all as read',
                                style: TextStyle(
                                  color: _isDarkMode
                                      ? const Color(0xFF38C6C7)
                                      : _teal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      _buildNotificationSection(
                        'Today',
                        notifications,
                      ),
                      _buildNotificationSection(
                        'Yesterday',
                        notifications,
                      ),
                      _buildNotificationSection(
                        'Earlier',
                        notifications,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
