
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:atlas/shared/widgets/animated_navigation_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _muted = Color(0xFF82949D);
  static const Color _lightBackground = Color(0xFFF7FCFC);

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'English';

  void _openSavedPlaces() {
    context.push('/saved-places');
  }

  void _showLanguageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Language',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 16),
              ...['English', 'Sinhala', 'Tamil'].map((language) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(language),
                  trailing: _selectedLanguage == language
                      ? const Icon(Icons.check_circle, color: _teal)
                      : null,
                  onTap: () {
                    setState(() => _selectedLanguage = language);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showInformation(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: _teal),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text(
          'Are you sure you want to sign out of your Atlas account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.go('/sign-in');
            },
            child: const Text(
              'Log Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,


      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 30, 25, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),

              _buildProfileCard(),
              const SizedBox(height: 30),

              _buildSectionLabel('ACCOUNT'),
              const SizedBox(height: 12),
              _buildAccountSection(),
              const SizedBox(height: 25),

              _buildSectionLabel('PREFERENCES'),
              const SizedBox(height: 12),
              _buildPreferencesSection(),
              const SizedBox(height: 25),

              _buildSectionLabel('SUPPORT'),
              const SizedBox(height: 12),
              _buildSupportSection(),
              const SizedBox(height: 25),

              _buildLogoutButton(),
              const SizedBox(height: 25),

              _buildFooter(),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
      // Animated Bottom Navigation
      bottomNavigationBar: const AnimatedNavigationBar(
        selectedIndex: 4,
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: TextStyle(
            color: Colors.black,
            fontSize: 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Manage & Modify Account',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFDCE5E9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFDCE5E9),
                width: 2,
              ),
              color: _lightBackground,
            ),
            child: const CircleAvatar(
              backgroundColor: Color(0xFFE4F5F2),
              child: Icon(
                Icons.person,
                size: 35,
                color: _teal,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Mohamed Aseem',
            style: TextStyle(
              color: Color(0xFF244A78),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Aseem@mail.com',
            style: TextStyle(
              color: Color(0xFF66717D),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF555F68),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return _sectionContainer(
      children: [
        _navigationTile(
          icon: Icons.person_outline_rounded,
          title: 'Manage Profile',
          subtitle: 'Personal information',
          onTap: () => context.push('/profile'),
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.shield_outlined,
          title: 'Security & Privacy',
          subtitle: 'Account security',
          onTap: () => context.push('/security-privacy'),
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.bookmark_border_rounded,
          title: 'Saved Places',
          subtitle: 'Your favourite destinations',
          onTap: _openSavedPlaces,
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.event_note_outlined,
          title: 'My Itinerary',
          subtitle: 'View your planned travel activities',
          onTap: () => context.push('/trip-itinerary'),
        ),
      ],
    );
  }

  Widget _buildPreferencesSection() {
    return _sectionContainer(
      children: [
        _switchTile(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          subtitle: 'Push & alerts',
          value: _notificationsEnabled,
          onChanged: (value) {
            setState(() => _notificationsEnabled = value);
          },
        ),
        _buildDivider(),
        _switchTile(
          icon: Icons.dark_mode_outlined,
          title: 'Dark Mode',
          subtitle: 'Match system theme',
          value: _darkModeEnabled,
          onChanged: (value) {
            setState(() => _darkModeEnabled = value);
          },
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.language_rounded,
          title: 'Language',
          subtitle: 'App language',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _teal,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _selectedLanguage,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
                size: 21,
              ),
            ],
          ),
          onTap: () => context.push('/language'),
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return _sectionContainer(
      children: [
        _navigationTile(
          icon: Icons.policy_outlined,
          title: 'Terms & Policies',
          subtitle: 'Privacy & terms of service',
          onTap: () => context.push('/terms'),
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.info_outline_rounded,
          title: 'About Atlas',
          subtitle: 'Mission & release notes',
          onTap: () => context.push('/about'),
        ),
      ],
    );
  }

  Widget _sectionContainer({
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _navigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            _iconCircle(icon),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF555B65),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                  size: 21,
                ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          _iconCircle(icon),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF555B65),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: const Color(0xFF9AE9E1),
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE4E9EB),
            inactiveThumbColor: Colors.white,
            trackOutlineColor:
            WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }

  Widget _iconCircle(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: _teal,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFE4E9EB),
    );
  }

  Widget _buildLogoutButton() {
    return InkWell(
      onTap: _confirmLogout,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE0DE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout,
                color: Color(0xFFC83F3F),
                size: 20,
              ),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Log Out',
                    style: TextStyle(
                      color: Color(0xFFB52F35),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Sign out of your Atlas account',
                    style: TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward,
              color: Color(0xFFD16C6C),
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_border,
            color: Color(0xFF175B9C),
            size: 16,
          ),
          SizedBox(width: 6),
          Text(
            'Atlas • Version 1.0.0',
            style: TextStyle(
              color: Color(0xFF555F68),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
