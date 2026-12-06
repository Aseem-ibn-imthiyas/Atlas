
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AboutAtlasScreen extends StatelessWidget {
  const AboutAtlasScreen({super.key});

  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF9AE9E1);
  static const Color _background = Color(0xFFF7F9FC);
  static const Color _muted = Color(0xFF65717D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 22, 30, 20),
          child: Column(
            children: [
              _buildHeader(context),
              const Spacer(flex: 3),
              _buildAppInformation(),
              const Spacer(flex: 4),
              _buildMadeWithCare(),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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

  Widget _buildAppInformation() {
    return Column(
      children: [
        Container(
          width: 118,
          height: 118,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              'assets/images/atlas_logo.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.image_not_supported_outlined,
                  color: _teal,
                  size: 45,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 13),
        const Text(
          'ATLAS.',
          style: TextStyle(
            color: _navy,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Your Travel, Your Journey',
          style: TextStyle(
            color: _muted,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _versionBadge('Version 1.0.0'),
            const SizedBox(width: 8),
            _versionBadge('Build 1'),
          ],
        ),
        const SizedBox(height: 9),
        const Text(
          'Developed as part of Mobile Application Development',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF46515D),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Copyright © 2026 Atlas',
          style: TextStyle(
            color: _muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _versionBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _turquoise,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _teal,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildMadeWithCare() {
    return Column(
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: const BoxDecoration(
            color: _turquoise,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.favorite,
            color: _navy,
            size: 19,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Made with Care',
          style: TextStyle(
            color: _navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Helping build Travel habits, Travel more.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
