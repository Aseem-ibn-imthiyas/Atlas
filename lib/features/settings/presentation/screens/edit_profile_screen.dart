
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';

import 'package:atlas/core/services/local_profile_image_service.dart';

import 'package:atlas/features/settings/providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends ConsumerState<EditProfileScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF9AE9E1);
  static const Color _background = Color(0xFFF7F9FC);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();

  bool _isLoadingProfile = true;
  bool _isSaving = false;
  String? _profileError;

  String _memberSince = '';
  bool _emailVerified = false;

  final LocalProfileImageService _profileImageService =
  LocalProfileImageService();

  String? _profileImagePath;
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ref.read(userProfileProvider.future);

      final savedImagePath =
      await _profileImageService.getSavedImagePath();

      if (!mounted) return;

      final user = FirebaseAuth.instance.currentUser;

      _nameController.text = profile['fullName'] as String? ?? '';
      _emailController.text = user?.email ?? '';
      _usernameController.text = profile['username'] as String? ?? '';

      _emailVerified = user?.emailVerified ?? false;

      final creationDate = user?.metadata.creationTime;
      _memberSince = creationDate != null
          ? _formatMemberSince(creationDate)
          : 'Unavailable';

      setState(() {
        _isLoadingProfile = false;
        _profileError = null;
        _profileImagePath = savedImagePath;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingProfile = false;
        _profileError = 'Unable to load your profile. Please try again.';
      });
    }
  }

  String _formatMemberSince(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickProfileImage() async {
    if (_isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final imagePath =
      await _profileImageService.pickAndSaveImage();

      if (!mounted) return;

      if (imagePath != null) {
        setState(() {
          _profileImagePath = imagePath;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated successfully'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update profile picture. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final profileService =
      ref.read(firebaseProfileServiceProvider);

      await profileService.updateProfile(
        fullName: _nameController.text.trim(),
        username: _usernameController.text.trim(),
      );

      if (!mounted) return;

      ref.invalidate(userProfileProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile changes saved successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      setState(() {
        _isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save profile. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _cancelChanges() {
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: _isLoadingProfile
              ? const Center(
            child: CircularProgressIndicator(
              color: _teal,
            ),
          )
              : _profileError != null
              ? _buildErrorState()
              : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              30,
              22,
              30,
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _buildProfileCard(),
                const SizedBox(height: 16),
                _buildPersonalInformation(),
                const SizedBox(height: 16),
                _buildAccountInformation(),
                const SizedBox(height: 24),

                // Bottom Action Bar inside scroll area
                _buildBottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              _profileError!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _navy,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoadingProfile = true;
                  _profileError = null;
                });

                ref.invalidate(userProfileProvider);
                _loadProfile();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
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
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 86,
                height: 86,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFDCE5E9),
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  backgroundColor: const Color(0xFFE4F5F2),
                  backgroundImage: _profileImagePath != null
                      ? FileImage(File(_profileImagePath!))
                      : null,
                  child: _profileImagePath == null
                      ? const Icon(
                    Icons.person,
                    size: 48,
                    color: _teal,
                  )
                      : null,
                ),
              ),
              Positioned(
                right: -2,
                bottom: 0,
                child: GestureDetector(
                  onTap: _isPickingImage ? null : _pickProfileImage,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: _teal,
                      shape: BoxShape.circle,
                    ),
                    child: _isPickingImage
                        ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Text(
            _nameController.text,
            style: const TextStyle(
              color: _navy,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _emailController.text,
            style: const TextStyle(
              color: Color(0xFF66717D),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            Icons.badge_outlined,
            'Personal Information',
            'Manage your identity across Atlas',
          ),
          const SizedBox(height: 24),
          _buildInput(
            label: 'Full Name',
            controller: _nameController,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),
          _buildInput(
            label: 'Email Address',
            controller: _emailController,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            readOnly: true,
          ),
          const SizedBox(height: 14),
          _buildInput(
            label: 'Username',
            controller: _usernameController,
            icon: Icons.alternate_email,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountInformation() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            Icons.account_box_outlined,
            'Account Information',
          ),
          const SizedBox(height: 23),
          _accountInfoTile(
            icon: Icons.calendar_today_outlined,
            title: 'Member Since',
            value: _memberSince,
            trailing: '',
          ),
          const SizedBox(height: 9),
          _accountInfoTile(
            icon: Icons.shield_outlined,
            title: 'Account Status',
            value: _emailVerified
                ? 'Email Verified'
                : 'Email Not Verified',
            trailing: _emailVerified ? 'Verified' : 'Pending',
            active: _emailVerified,
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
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
      String title, [
        String? subtitle,
      ]) {
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: const BoxDecoration(
            color: _turquoise,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _navy,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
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
              if (subtitle != null)
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF555F68),
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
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
          height: 52,
          decoration: BoxDecoration(
            color: _turquoise,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'This field is required';
              }

              if (keyboardType == TextInputType.emailAddress &&
                  !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value.trim())) {
                return 'Enter a valid email address';
              }

              return null;
            },
            style: const TextStyle(
              color: _navy,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: _navy,
                size: 19,
              ),
              suffixIcon: readOnly
                  ? const Icon(
                Icons.lock_outline,
                color: _navy,
                size: 17,
              )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
              ),
              filled: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _accountInfoTile({
    required IconData icon,
    required String title,
    required String value,
    required String trailing,
    bool active = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: _turquoise,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: _navy,
            size: 20,
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF444B55),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (active)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: _teal,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.circle,
                    color: Colors.white,
                    size: 8,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Verified',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else if (trailing.isNotEmpty)
            Text(
              trailing,
              style: const TextStyle(
                color: _navy,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: OutlinedButton(
              onPressed: _isSaving ? null : _cancelChanges,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _teal,
                side: BorderSide.none,
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveChanges,
              icon: _isSaving
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Icon(Icons.check, size: 18),
              label: Text(
                _isSaving ? 'Saving...' : 'Save Changes',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                foregroundColor: Colors.white,
                elevation: 3,
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
