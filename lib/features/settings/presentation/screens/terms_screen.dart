
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF9AE9E1);
  static const Color _background = Color(0xFFF7F9FC);
  static const Color _bodyText = Color(0xFF515E6D);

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
              _buildHeader(context),
              const SizedBox(height: 22),
              _buildIntroductionCard(),
              const SizedBox(height: 26),

              _buildSection(
                number: 'SECTION 01',
                title: 'General Terms',
                paragraphs: const [
                  'By accessing and using Atlas Travel, you agree to comply with these Terms of Service. These terms govern your access to and use of the application\'s travel planning, destination exploration, itinerary management, and travel-related features. You agree to use Atlas Travel responsibly and provide accurate information when creating travel plans and managing your trips. You are responsible for maintaining the confidentiality of your account credentials and for all activities performed through your account.',
                  'Atlas Travel is intended to help users discover destinations and organise their travel experiences. Users must not misuse the application, interfere with its functionality, or use it to distribute harmful, misleading, or inappropriate content.',
                ],
              ),

              const SizedBox(height: 28),

              _buildSection(
                number: 'SECTION 02',
                title: 'Privacy Policy',
                paragraphs: const [
                  'Atlas Travel respects your privacy and is committed to protecting your personal information. The application may collect and store information such as your account details, saved destinations, travel itineraries, and personal preferences to provide and improve its services. Your information will be handled securely and used only for purposes related to the application\'s functionality and user experience.',
                  'We do not share your personal information with third parties without your consent, except where required by law or necessary to provide essential application services. You are responsible for keeping your account information secure and should avoid sharing sensitive personal details through the application.',
                ],
              ),

              const SizedBox(height: 28),

              _buildSection(
                number: 'SECTION 03',
                title: 'Travel Disclaimer',
                paragraphs: const [
                  'Atlas Travel provides destination information, travel recommendations, and itinerary management features for informational and planning purposes only. While we aim to provide accurate and up-to-date information, we do not guarantee the completeness, accuracy, or availability of travel information, attractions, accommodation, or transportation services.',
                  'Users are responsible for verifying travel details, including local regulations, safety conditions, booking requirements, and travel restrictions before making travel decisions. Atlas Travel is not responsible for changes to travel arrangements, service availability, or any loss or inconvenience resulting from reliance on the information provided within the application.',
                ],
              ),

              const SizedBox(height: 42),
              _buildFooter(),
              const SizedBox(height: 5),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info,
              color: _navy,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Terms of Services',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'These terms outline your legal rights, responsibilities, key travel disclaimers using Atlas.',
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

  Widget _buildSection({
    required String number,
    required String title,
    required List<String> paragraphs,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: const TextStyle(
            color: _teal,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          title,
          style: const TextStyle(
            color: _teal,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ...paragraphs.asMap().entries.map((entry) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: entry.key == paragraphs.length - 1 ? 0 : 22,
            ),
            child: Text(
              entry.value,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                color: _bodyText,
                fontSize: 13.5,
                height: 1.65,
                letterSpacing: 0.05,
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: _turquoise,
        borderRadius: BorderRadius.circular(23),
      ),
      child: const Column(
        children: [
          Text(
            'End of Terms of Service',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _teal,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Last Updated: November 2026',
            style: TextStyle(
              color: Color(0xFF45616A),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
