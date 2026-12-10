
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'package:atlas/app/theme/theme_provider.dart';
import 'package:atlas/core/services/firebase_auth_service.dart';

class SecurityPrivacyScreen extends ConsumerStatefulWidget {
  const SecurityPrivacyScreen({super.key});

  @override
  ConsumerState<SecurityPrivacyScreen> createState() =>
      _SecurityPrivacyScreenState();
}

class _SecurityPrivacyScreenState
    extends ConsumerState<SecurityPrivacyScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF9AE9E1);

  bool get _isDarkMode => ref.watch(themeProvider);

  Color get _backgroundColor =>
      _isDarkMode ? const Color(0xFF101C22) : Colors.white;

  Color get _cardColor =>
      _isDarkMode ? const Color(0xFF1B2A32) : Colors.white;

  Color get _primaryTextColor =>
      _isDarkMode ? const Color(0xFFF1F5F6) : _navy;

  Color get _secondaryTextColor =>
      _isDarkMode ? const Color(0xFFB0BEC5) : const Color(0xFF4F5962);

  Color get _borderColor =>
      _isDarkMode ? const Color(0xFF344750) : const Color(0xFFE4E9EB);

  Color get _mutedColor =>
      _isDarkMode ? const Color(0xFF82949D) : const Color(0xFF555F68);

  Color get _softColor =>
      _isDarkMode ? const Color(0xFF263A43) : const Color(0xFFE4F5F2);

  final FirebaseAuthService _authService = FirebaseAuthService();

  String _email = '';
  String _deviceName = 'Loading device information...';
  String _deviceDetails = '';

  bool _isLoadingDevice = true;
  bool _isSendingResetEmail = false;

  @override
  void initState() {
    super.initState();
    _loadAccountInformation();
    _loadDeviceInformation();
  }

  void _loadAccountInformation() {
    final user = FirebaseAuth.instance.currentUser;

    setState(() {
      _email = user?.email ?? '';
    });
  }

  Future<void> _loadDeviceInformation() async {
    try {
      final deviceInfo = DeviceInfoPlugin();

      String name;
      String details;
      IconData icon;

      if (defaultTargetPlatform == TargetPlatform.android) {
        final info = await deviceInfo.androidInfo;

        name = '${info.manufacturer} ${info.model}'.trim();
        details = 'Android ${info.version.release}';
        icon = Icons.phone_android_outlined;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final info = await deviceInfo.iosInfo;

        name = info.name;
        details = '${info.model} • iOS ${info.systemVersion}';
        icon = Icons.phone_iphone_outlined;
      } else {
        name = 'Current Device';
        details = defaultTargetPlatform.name;
        icon = Icons.devices_outlined;
      }

      if (!mounted) return;

      setState(() {
        _deviceName = name.isNotEmpty ? name : 'Current Device';
        _deviceDetails = details;
        _isLoadingDevice = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _deviceName = 'Current Device';
        _deviceDetails = 'Device information unavailable';
        _isLoadingDevice = false;
      });
    }
  }

  Future<void> _sendPasswordResetEmail() async {
    if (_email.isEmpty) {
      _showMessage('No email address found for this account.');
      return;
    }

    setState(() {
      _isSendingResetEmail = true;
    });

    try {
      await _authService.sendPasswordResetEmail(
        email: _email,
      );

      if (!mounted) return;

      _showMessage(
        'Password reset email sent successfully to $_email',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'The registered email address is invalid.';
          break;
        case 'user-not-found':
          message = 'No account was found for this email address.';
          break;
        case 'too-many-requests':
          message = 'Too many requests. Please try again later.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Unable to send password reset email.';
      }

      _showMessage(message);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSendingResetEmail = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: _backgroundColor,
      ),
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(30, 22, 30, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _buildChangePasswordCard(),
                const SizedBox(height: 32),
                _buildLoginDevicesCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          child: Icon(
            Icons.arrow_back,
            color: _primaryTextColor,
            size: 23,
          ),
        ),
        const SizedBox(width: 9),
        Text(
          'Security & Privacy',
          style: TextStyle(
            color: _primaryTextColor,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
      ],
    );
  }

  // PASSWORD RESET CARD

  Widget _buildChangePasswordCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            Icons.lock_reset_rounded,
            'Reset Password',
            'Receive a secure password reset link through your registered email address.',
          ),
          const SizedBox(height: 21),

          Text(
            'Registered Email Address',
            style: TextStyle(
              color: _secondaryTextColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            decoration: BoxDecoration(
              color: _softColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.email_outlined,
                  color: _navy,
                  size: 19,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    _email.isNotEmpty
                        ? _email
                        : 'No registered email available',
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 21),

          SizedBox(
            width: double.infinity,
            height: 49,
            child: ElevatedButton(
              onPressed: _isSendingResetEmail || _email.isEmpty
                  ? null
                  : _sendPasswordResetEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                disabledBackgroundColor: _mutedColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _isSendingResetEmail
                  ? const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Text(
                'Send Password Reset Email',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // LOGIN DEVICE CARD

  Widget _buildLoginDevicesCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            Icons.devices_outlined,
            'Login Device',
            'Information about the device currently signed in to your Atlas account.',
          ),
          const SizedBox(height: 21),

          _buildCurrentDeviceTile(),
        ],
      ),
    );
  }

  Widget _buildCurrentDeviceTile() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: _softColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            defaultTargetPlatform == TargetPlatform.iOS
                ? Icons.phone_iphone_outlined
                : defaultTargetPlatform == TargetPlatform.android
                ? Icons.phone_android_outlined
                : Icons.devices_outlined,
            color: _navy,
            size: 23,
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoadingDevice
                      ? 'Detecting device...'
                      : _deviceName,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _deviceDetails,
                  style: const TextStyle(
                    color: Color(0xFF44545B),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: _teal,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Text(
              'Active now',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SECTION CARD

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(23, 23, 23, 23),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(25),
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
      child: child,
    );
  }

  // SECTION HEADING

  Widget _sectionHeading(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _isDarkMode
                ? const Color(0xFF344750)
                : _turquoise,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _isDarkMode ? _turquoise : _navy,
            size: 21,
          ),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: _primaryTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: _secondaryTextColor,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
