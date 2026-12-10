
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:atlas/app/localization/locale_provider.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() =>
      _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF9AE9E1);
  static const Color _background = Color(0xFFF7F9FC);

  String? _selectedLanguage;

  bool _isSaving = false;

  final List<_LanguageOption> _languages = const [
    _LanguageOption(
      name: 'English',
      code: 'EN',
      nativeName: 'Default',
      flag: '🇬🇧',
    ),
    _LanguageOption(
      name: 'Tamil',
      code: 'TA',
      nativeName: 'தமிழ்',
      flag: '🇱🇰',
    ),
  ];

  String _getCurrentLanguage() {
    final locale = ref.read(localeProvider);

    return locale.languageCode == 'ta' ? 'Tamil' : 'English';
  }

  void _selectLanguage(String language) {
    setState(() {
      _selectedLanguage = language;
    });
  }

  Future<void> _saveLanguage() async {
    if (_isSaving) return;

    final selectedLanguage =
        _selectedLanguage ?? _getCurrentLanguage();

    setState(() {
      _isSaving = true;
    });

    try {
      final locale = Locale(
        selectedLanguage == 'Tamil' ? 'ta' : 'en',
      );

      await ref.read(localeProvider.notifier).setLocale(locale);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$selectedLanguage selected successfully',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      context.pop(selectedLanguage);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save language. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage =
        _selectedLanguage ?? _getCurrentLanguage();

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(30, 22, 30, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 22),
                    _buildIntroductionCard(),
                    const SizedBox(height: 30),
                    _buildLanguagesHeader(),
                    const SizedBox(height: 15),
                    ..._languages.map(
                          (language) => Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: _buildLanguageCard(
                          language,
                          currentLanguage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildBottomBar(),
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

  Widget _buildIntroductionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 19,
      ),
      decoration: BoxDecoration(
        color: _turquoise,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.language_rounded,
              color: _navy,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Your Language',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Select your preferred dialect and terminology for Atlas.',
                  style: TextStyle(
                    color: Color(0xFF3E5960),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagesHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Languages',
                style: TextStyle(
                  color: _navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Select one language to continue',
                style: TextStyle(
                  color: Color(0xFF4F5962),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: _teal,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            '2 OPTIONS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageCard(
      _LanguageOption language,
      String currentLanguage,
      ) {
    final selected = currentLanguage == language.name;

    return GestureDetector(
      onTap: () => _selectLanguage(language.name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFD6F5F2)
              : Colors.white,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(
            color: selected
                ? const Color(0xFFD6F5F2)
                : const Color(0xFFF0F2F4),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: _turquoise,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                language.flag,
                style: const TextStyle(fontSize: 19),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        language.name,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _teal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          language.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    language.nativeName,
                    style: const TextStyle(
                      color: Color(0xFF4F5962),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: selected
                    ? _teal
                    : const Color(0xFFD6F5F2),
                shape: BoxShape.circle,
              ),
              child: selected
                  ? const Icon(
                Icons.check,
                color: Colors.white,
                size: 18,
              )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(30, 12, 30, 20),
      color: _background,
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 57,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveLanguage,
              style: ElevatedButton.styleFrom(
                backgroundColor: _teal,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(35),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text(
                'Save Language',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Can change language preferences later in Settings.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF444B55),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption {
  final String name;
  final String code;
  final String nativeName;
  final String flag;

  const _LanguageOption({
    required this.name,
    required this.code,
    required this.nativeName,
    required this.flag,
  });
}
