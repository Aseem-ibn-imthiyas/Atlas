
import 'dart:io';
import 'package:atlas/core/services/local_profile_image_service.dart';
import 'package:atlas/core/services/firebase_profile_service.dart';
import 'package:atlas/shared/widgets/animated_navigation_bar.dart';
import 'package:atlas/app/theme/theme_provider.dart';
import 'package:atlas/app/localization/locale_provider.dart';
import 'package:atlas/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:atlas/shared/widgets/connection_status_badge.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with WidgetsBindingObserver {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);

  bool get _isDarkMode => ref.watch(themeProvider);

  AppLocalizations get _l10n =>
      AppLocalizations.of(context)!;

  Color get _backgroundColor =>
      _isDarkMode ? const Color(0xFF101C22) : Colors.white;

  Color get _cardColor =>
      _isDarkMode ? const Color(0xFF1B2A32) : Colors.white;

  Color get _primaryTextColor =>
      _isDarkMode ? const Color(0xFFF1F5F6) : _navy;

  Color get _secondaryTextColor =>
      _isDarkMode ? const Color(0xFFB0BEC5) : const Color(0xFF555B65);

  Color get _borderColor =>
      _isDarkMode ? const Color(0xFF344750) : const Color(0xFFE4E9EB);

  Color get _mutedColor =>
      _isDarkMode ? const Color(0xFF82949D) : const Color(0xFF555F68);

  bool _notificationsEnabled = false;

  final LocalProfileImageService _profileImageService =
  LocalProfileImageService();

  String _fullName = '';
  String _email = '';
  String? _profileImagePath;

  void _openSavedPlaces() {
    context.push('/saved-places');
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadProfileImage();
    _loadNotificationPermission();
  }

  Future<void> _loadNotificationPermission() async {
    final status = await Permission.notification.status;

    if (!mounted) return;

    setState(() {
      _notificationsEnabled =
          status.isGranted || status.isProvisional;
    });
  }

  Future<void> _handleNotificationToggle(bool enabled) async {
    if (enabled) {
      final status = await Permission.notification.request();

      if (!mounted) return;

      setState(() {
        _notificationsEnabled =
            status.isGranted || status.isProvisional;
      });

      if (!_notificationsEnabled) {
        if (status.isPermanentlyDenied) {
          await openAppSettings();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _l10n.notificationPermissionDenied,
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } else {
      await openAppSettings();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadNotificationPermission();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadProfileImage() async {
    try {
      final imagePath =
      await _profileImageService.getSavedImagePath();

      final user = FirebaseAuth.instance.currentUser;
      final profile = await FirebaseProfileService().getProfile();

      if (!mounted) return;

      setState(() {
        _profileImagePath = imagePath;
        _fullName = profile['fullName'] as String? ??
            user?.displayName ??
            '';
        _email = user?.email ?? '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _email = FirebaseAuth.instance.currentUser?.email ?? '';
        _fullName =
            FirebaseAuth.instance.currentUser?.displayName ?? '';
      });
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          backgroundColor: _cardColor,
          title: Text(
            l10n.logoutTitle,
            style: TextStyle(color: _primaryTextColor),
          ),
          content: Text(
            l10n.logoutConfirmation,
            style: TextStyle(color: _secondaryTextColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                try {
                  await FirebaseAuth.instance.signOut();
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.unableToSignOut),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text(
                l10n.logoutTitle,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final isTamil =
        ref.watch(localeProvider).languageCode == 'ta';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: _backgroundColor,
        statusBarIconBrightness:
        _isDarkMode ? Brightness.light : Brightness.dark,
        statusBarBrightness:
        _isDarkMode ? Brightness.dark : Brightness.light,
      ),
        child: Theme(
          data: Theme.of(context).copyWith(
            brightness: _isDarkMode
                ? Brightness.dark
                : Brightness.light,
            scaffoldBackgroundColor: _backgroundColor,
          ),
          child: Scaffold(
            backgroundColor: _backgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(25, 30, 25, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 16),

                const ConnectionStatusBadge(),
                const SizedBox(height: 24),

                _buildProfileCard(),
                const SizedBox(height: 30),

                _buildSectionLabel(_l10n.accountSection),
                const SizedBox(height: 12),
                _buildAccountSection(),
                const SizedBox(height: 25),

                _buildSectionLabel(_l10n.preferencesSection),
                const SizedBox(height: 12),
                _buildPreferencesSection(
                  isTamil ? _l10n.tamil : _l10n.english,
                ),
                const SizedBox(height: 25),

                _buildSectionLabel(_l10n.supportSection),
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
            bottomNavigationBar: const AnimatedNavigationBar(
              selectedIndex: 4,
            ),
          ),
        ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.settings,
          style: TextStyle(
            color: _primaryTextColor,
            fontSize: 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          _l10n.settingsSubtitle,
          style: TextStyle(
            color: _secondaryTextColor,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PROFILE CARD
  // ============================================================

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDarkMode ? 0.12 : 0.025,
            ),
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
                color: _borderColor,
                width: 2,
              ),
              color: _isDarkMode
                  ? const Color(0xFF263A43)
                  : const Color(0xFFF7FCFC),
            ),
            child: CircleAvatar(
              backgroundColor: _isDarkMode
                  ? const Color(0xFF344750)
                  : const Color(0xFFE4F5F2),
              backgroundImage: _profileImagePath != null
                  ? FileImage(File(_profileImagePath!))
                  : null,
              child: _profileImagePath == null
                  ? const Icon(
                Icons.person,
                size: 35,
                color: _teal,
              )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _fullName.isNotEmpty
                ? _fullName
                : _l10n.atlasUser,
            style: TextStyle(
              color: _primaryTextColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _email,
            style: TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION LABEL
  // ============================================================

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          color: _mutedColor,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  // ============================================================
  // ACCOUNT SECTION
  // ============================================================

  Widget _buildAccountSection() {
    return _sectionContainer(
      children: [
        _navigationTile(
          icon: Icons.person_outline_rounded,
          title: _l10n.manageProfile,
          subtitle: _l10n.personalInformation,
          onTap: () async {
            await context.push('/profile');
            await _loadProfileImage();
          },
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.shield_outlined,
          title: _l10n.securityPrivacy,
          subtitle: _l10n.accountSecurity,
          onTap: () => context.push('/security-privacy'),
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.bookmark_border_rounded,
          title: _l10n.savedPlaces,
          subtitle: _l10n.favouriteDestinations,
          onTap: _openSavedPlaces,
        ),
      ],
    );
  }

  // ============================================================
  // PREFERENCES SECTION
  // ============================================================

  Widget _buildPreferencesSection(String selectedLanguage) {
    return _sectionContainer(
      children: [
        _switchTile(
          icon: Icons.notifications_none_rounded,
          title: _l10n.notificationsTitle,
          subtitle: _l10n.pushAlerts,
          value: _notificationsEnabled,
          onChanged: _handleNotificationToggle,
        ),
        _buildDivider(),
        _switchTile(
          icon: Icons.dark_mode_outlined,
          title: _l10n.darkMode,
          subtitle: _l10n.darkModeSubtitle,
          value: ref.watch(themeProvider),
          onChanged: (value) {
            ref.read(themeProvider.notifier).toggleTheme(value);
          },
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.language_rounded,
          title: _l10n.language,
          subtitle: _l10n.appLanguage,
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
                  selectedLanguage,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.chevron_right,
                color: _mutedColor,
                size: 21,
              ),
            ],
          ),
          onTap: () => context.push('/language'),
        ),
      ],
    );
  }

  // ============================================================
  // SUPPORT SECTION
  // ============================================================

  Widget _buildSupportSection() {
    return _sectionContainer(
      children: [
        _navigationTile(
          icon: Icons.policy_outlined,
          title: _l10n.termsPolicies,
          subtitle: _l10n.privacyTerms,
          onTap: () => context.push('/terms'),
        ),
        _buildDivider(),
        _navigationTile(
          icon: Icons.info_outline_rounded,
          title: _l10n.aboutAtlas,
          subtitle: _l10n.missionReleaseNotes,
          onTap: () => context.push('/about'),
        ),
      ],
    );
  }

  // ============================================================
  // SECTION CONTAINER
  // ============================================================

  Widget _sectionContainer({
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: _isDarkMode
              ? _borderColor
              : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDarkMode ? 0.12 : 0.035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // ============================================================
  // NAVIGATION TILE
  // ============================================================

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
                    style: TextStyle(
                      color: _primaryTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: _secondaryTextColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: _mutedColor,
                  size: 21,
                ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SWITCH TILE
  // ============================================================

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
                  style: TextStyle(
                    color: _primaryTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: _secondaryTextColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: _isDarkMode
                ? const Color(0xFF20AFAF)
                : const Color(0xFF9AE9E1),
            activeThumbColor: Colors.white,
            inactiveTrackColor: _isDarkMode
                ? const Color(0xFF455A64)
                : const Color(0xFFE4E9EB),
            inactiveThumbColor: _isDarkMode
                ? const Color(0xFFB0BEC5)
                : Colors.white,
            trackOutlineColor:
            WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ICON CIRCLE
  // ============================================================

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

  // ============================================================
  // DIVIDER
  // ============================================================

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: _borderColor,
    );
  }

  // ============================================================
  // LOGOUT BUTTON
  // ============================================================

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
          color: _cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isDarkMode
                ? _borderColor
                : Colors.transparent,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: _isDarkMode ? 0.12 : 0.035,
              ),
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
              decoration: BoxDecoration(
                color: _isDarkMode
                    ? const Color(0xFF493334)
                    : const Color(0xFFFFE0DE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.logout,
                color: Color(0xFFC83F3F),
                size: 20,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _l10n.logoutTitle,
                    style: const TextStyle(
                      color: Color(0xFFB52F35),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _l10n.logoutSubtitle,
                    style: TextStyle(
                      color: _secondaryTextColor,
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

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_border,
            color: _isDarkMode
                ? const Color(0xFF38C6C7)
                : const Color(0xFF175B9C),
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            'Atlas • Version 1.0.0',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
