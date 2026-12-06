
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SecurityPrivacyScreen extends StatefulWidget {
  const SecurityPrivacyScreen({super.key});

  @override
  State<SecurityPrivacyScreen> createState() =>
      _SecurityPrivacyScreenState();
}

class _SecurityPrivacyScreenState extends State<SecurityPrivacyScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF9AE9E1);
  static const Color _background = Color(0xFFF7F9FC);

  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  final List<_LoginDevice> _devices = [
    _LoginDevice(
      name: 'Google Pixel 7',
      details: 'Android 14 • HealthMate v2.4',
      lastActive: 'Active now',
      icon: Icons.phone_android_outlined,
      active: true,
    ),
    _LoginDevice(
      name: 'Chrome on macOS',
      details: 'Berkeley, CA',
      lastActive: 'Last active 2 hours ago',
      icon: Icons.laptop_mac_outlined,
    ),
    _LoginDevice(
      name: 'HealthMate for iPad',
      details: 'San Jose, CA',
      lastActive: 'Last active Oct 22, 2024',
      icon: Icons.tablet_mac_outlined,
    ),
  ];

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _updatePassword() {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password update submitted successfully'),
      ),
    );
  }

  void _signOutDevice(_LoginDevice device) {
    if (device.active) return;

    setState(() {
      _devices.remove(device);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${device.name} signed out'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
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
    );
  }

  Widget _buildHeader() {
    return Row(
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
          'Settings',
          style: TextStyle(
            color: Colors.black,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
      ],
    );
  }

  Widget _buildChangePasswordCard() {
    return _sectionCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeading(
              Icons.lock_reset_rounded,
              'Change Password',
              'Update your account credentials to keep Atlas records safe.',
            ),
            const SizedBox(height: 21),

            _buildPasswordField(
              label: 'Current Password',
              controller: _currentPasswordController,
              visible: _showCurrentPassword,
              onVisibilityChanged: (value) {
                setState(() => _showCurrentPassword = value);
              },
              icon: Icons.key_outlined,
            ),
            const SizedBox(height: 17),

            _buildPasswordField(
              label: 'New Password',
              controller: _newPasswordController,
              visible: _showNewPassword,
              onVisibilityChanged: (value) {
                setState(() => _showNewPassword = value);
              },
              icon: Icons.lock_outline,
              isNewPassword: true,
            ),
            const SizedBox(height: 17),

            _buildPasswordField(
              label: 'Confirm New Password',
              controller: _confirmPasswordController,
              visible: _showConfirmPassword,
              onVisibilityChanged: (value) {
                setState(() => _showConfirmPassword = value);
              },
              icon: Icons.lock_outline,
              isConfirmPassword: true,
            ),
            const SizedBox(height: 21),

            SizedBox(
              width: double.infinity,
              height: 49,
              child: ElevatedButton(
                onPressed: _updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Update Password',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool visible,
    required ValueChanged<bool> onVisibilityChanged,
    required IconData icon,
    bool isNewPassword = false,
    bool isConfirmPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF444B55),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: _turquoise,
            borderRadius: BorderRadius.circular(30),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: !visible,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }

              if (isNewPassword && value.length < 8) {
                return 'Password must contain at least 8 characters';
              }

              if (isConfirmPassword &&
                  value != _newPasswordController.text) {
                return 'Passwords do not match';
              }

              return null;
            },
            style: const TextStyle(
              color: _navy,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: _navy,
                size: 19,
              ),
              suffixIcon: IconButton(
                onPressed: () => onVisibilityChanged(!visible),
                icon: Icon(
                  visible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: _navy,
                  size: 19,
                ),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              filled: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginDevicesCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            Icons.devices_outlined,
            'Login Devices',
            'Review all authenticated sessions for this account.',
          ),
          const SizedBox(height: 21),
          ..._devices.map(
                (device) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildDeviceTile(device),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceTile(_LoginDevice device) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: _turquoise,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            device.icon,
            color: _navy,
            size: 21,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  device.active
                      ? device.details
                      : '${device.lastActive} • ${device.details}',
                  style: const TextStyle(
                    color: Color(0xFF44545B),
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          _buildDeviceAction(device),
        ],
      ),
    );
  }

  Widget _buildDeviceAction(_LoginDevice device) {
    return GestureDetector(
      onTap: device.active ? null : () => _signOutDevice(device),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: _teal,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          device.active ? 'Active now' : 'Sign Out',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(23, 23, 23, 23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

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
          decoration: const BoxDecoration(
            color: _turquoise,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _navy,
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
                style: const TextStyle(
                  color: _navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF4F5962),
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

class _LoginDevice {
  final String name;
  final String details;
  final String lastActive;
  final IconData icon;
  final bool active;

  const _LoginDevice({
    required this.name,
    required this.details,
    required this.lastActive,
    required this.icon,
    this.active = false,
  });
}
