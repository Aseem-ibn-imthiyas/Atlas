
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _teal = Color(0xFF20AFAF);
  static const Color _navy = Color(0xFF173B4A);
  static const Color _background = Color(0xFFF7FCFC);
  static const Color _muted = Color(0xFF888888);

  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      title: 'Trip Reminder',
      message: 'Your trip to Ella is coming up soon. Get ready for your adventure!',
      time: '10 min ago',
      category: 'Today',
      icon: Icons.luggage_rounded,
      color: const Color(0xFF38C6C7),
    ),
    _NotificationItem(
      title: 'New Destination Recommendation',
      message: 'Discover the beautiful beaches of Mirissa for your next getaway.',
      time: '2 hours ago',
      category: 'Today',
      icon: Icons.explore_rounded,
      color: const Color(0xFF41AE7E),
    ),
    _NotificationItem(
      title: 'Trip Updated',
      message: 'Your Kandy trip itinerary has been successfully updated.',
      time: 'Yesterday',
      category: 'Yesterday',
      icon: Icons.event_available_rounded,
      color: const Color(0xFF7C83D8),
      isRead: true,
    ),
    _NotificationItem(
      title: 'Journal Entry Saved',
      message: 'Your travel memories have been saved successfully.',
      time: 'Yesterday',
      category: 'Yesterday',
      icon: Icons.bookmark_rounded,
      color: const Color(0xFFE5A34B),
      isRead: true,
    ),
    _NotificationItem(
      title: 'Welcome to Atlas!',
      message: 'Start exploring destinations and planning your next journey.',
      time: '3 days ago',
      category: 'Earlier',
      icon: Icons.waving_hand_rounded,
      color: const Color(0xFF38A9B9),
      isRead: true,
    ),
  ];

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });
  }

  void _markAsRead(_NotificationItem notification) {
    if (!notification.isRead) {
      setState(() {
        notification.isRead = true;
      });
    }
  }

  List<_NotificationItem> _getNotifications(String category) {
    return _notifications
        .where((notification) => notification.category == category)
        .toList();
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: const Icon(
                Icons.arrow_back,
                color: _navy,
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Notifications',
              style: TextStyle(
                color: Colors.black,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
            const Spacer(),
            if (_unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _turquoise.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_unreadCount New',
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
        const Text(
          'Stay updated on your travel activities',
          style: TextStyle(
            color: Color(0xFF555555),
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
        style: const TextStyle(
          color: _navy,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(_NotificationItem notification) {
    return GestureDetector(
      onTap: () => _markAsRead(notification),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Colors.white
              : const Color(0xFFEFFFFF),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: notification.isRead
                ? const Color(0xFFEDF3F3)
                : _turquoise.withOpacity(0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: _navy.withOpacity(0.035),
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
                color: notification.color.withOpacity(0.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                notification.icon,
                color: notification.color,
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
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 5, left: 6),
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
                    style: const TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    notification.time,
                    style: const TextStyle(
                      color: _muted,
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

  Widget _buildNotificationSection(String title) {
    final items = _getNotifications(title);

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
                color: _turquoise.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: _teal,
                size: 43,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'You’re All Caught Up!',
              style: TextStyle(
                color: _navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You have no notifications at the moment.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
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
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 24),

              if (_notifications.isEmpty)
                _buildEmptyState()
              else ...[
                if (_unreadCount > 0)
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: _markAllAsRead,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Mark all as read',
                          style: TextStyle(
                            color: _teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),

                _buildNotificationSection('Today'),
                _buildNotificationSection('Yesterday'),
                _buildNotificationSection('Earlier'),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationItem {
  final String title;
  final String message;
  final String time;
  final String category;
  final IconData icon;
  final Color color;
  bool isRead;

  _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.category,
    required this.icon,
    required this.color,
    this.isRead = false,
  });
}
