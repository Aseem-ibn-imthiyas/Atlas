
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ViewActivityScreen extends StatefulWidget {
  const ViewActivityScreen({super.key});

  @override
  State<ViewActivityScreen> createState() => _ViewActivityScreenState();
}

class _ViewActivityScreenState extends State<ViewActivityScreen> {
  static const Color _primary = Color(0xFF087568);
  static const Color _navy = Color(0xFF102D38);
  static const Color _muted = Color(0xFF75838A);
  static const Color _softBlue = Color(0xFFE8F5FC);

  bool _showFullDescription = false;
  int _currentPhoto = 1;

  final String _description =
      'Visit the famous colonial railway viaduct, The morning blue express train traverse the bridge and take photos amongst the verdant tea plantations. Enjoy the peaceful atmosphere, beautiful surrounding mountains and breathtaking views of Ella.';

  final String _personalNotes =
      'Bring a camera with wide-angle lens, wear comfortable walking shoes for tea trail dirt paths, and carry 1,500 LKR for entry / coconut refreshments.';

  void _openFullItinerary() {
    context.push('/trip-itinerary');
  }

  void _openMaps() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Map navigation will be available soon.'),
      ),
    );
  }

  void _showPhotos() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/Elle.png',
                  fit: BoxFit.cover,
                  height: 300,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '1 / 4 Photos',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildHeroImage(),
              const SizedBox(height: 27),
              _buildActivityInformation(),
              const SizedBox(height: 32),
              _buildSchedule(),
              const SizedBox(height: 28),
              _buildAssociatedTrip(),
              const SizedBox(height: 29),
              _buildDescription(),
              const SizedBox(height: 40),
              _buildLocation(),
              const SizedBox(height: 28),
              _buildPersonalNotes(),
              const SizedBox(height: 28),
              _buildCost(),
            ],
          ),
        ),
      ),
    );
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
                color: Color(0xFF173B4A),
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'View Activity',
              style: TextStyle(
                color: Colors.black,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'View your activity details',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: SizedBox(
        width: double.infinity,
        height: 176,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/Elle.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFD5E6DF),
                  child: const Icon(
                    Icons.landscape_rounded,
                    size: 65,
                    color: _primary,
                  ),
                );
              },
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 12,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Sightseeing',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: _showPhotos,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xAA18272D),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '1/4 Photos',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 13,
              right: 12,
              bottom: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CENTRAL HIGHLANDS',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Ella, Badulla District',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xAA344B4B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.cloud_outlined,
                          size: 13,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '23°C · Clear Sky',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ],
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

  Widget _buildActivityInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Visit Nine Arch Bridge',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: _navy,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 16,
              color: _primary,
            ),
            SizedBox(width: 4),
            Text(
              'Demodara, Ella, Sri Lanka',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF536067),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: _primary,
            ),
            SizedBox(width: 5),
            Text(
              'Saturday, 12 Dec 2026',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF536067),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            _informationBadge(
              label: 'Planned',
              background: const Color(0xFF9BF0E2),
              foreground: const Color(0xFF006F63),
              icon: Icons.circle,
            ),
            const SizedBox(width: 8),
            _informationBadge(
              label: '1h 30m',
              background: const Color(0xFFDDF0FC),
              foreground: const Color(0xFF476575),
              icon: Icons.access_time_rounded,
            ),
          ],
        ),
      ],
    );
  }

  Widget _informationBadge({
    required String label,
    required Color background,
    required Color foreground,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 10,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchedule() {
    return _sectionCard(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.alarm_rounded,
                color: _primary,
                size: 17,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'ACTIVITY SCHEDULE',
                  style: TextStyle(
                    fontSize: 12,
                    color: _primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Text(
                'Morning slot',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF58646A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 23),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'START TIME',
                      style: TextStyle(
                        fontSize: 10,
                        color: _muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '08:30 AM',
                      style: TextStyle(
                        fontSize: 16,
                        color: _navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 9,
                      color: _primary,
                    ),
                    SizedBox(width: 5),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '1h 30m',
                            style: TextStyle(
                              fontSize: 10,
                              color: _primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Divider(
                            color: _primary,
                            thickness: 1.2,
                            height: 2,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: _primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'END TIME',
                      style: TextStyle(
                        fontSize: 10,
                        color: _muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '10:00 AM',
                      style: TextStyle(
                        fontSize: 16,
                        color: _navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                size: 14,
                color: _primary,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Calculated duration · Optimal morning photography',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF68757B),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssociatedTrip() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.explore_outlined,
                size: 16,
                color: Color(0xFF287B91),
              ),
              SizedBox(width: 7),
              Text(
                'ASSOCIATED TRIP & DAY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF287B91),
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ella Adventure',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Day 1 – Arrival & Iconic Viaduct',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF59666C),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '12 December 2026',
                      style: TextStyle(
                        fontSize: 11,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 41,
                height: 41,
                decoration: const BoxDecoration(
                  color: Color(0xFFE1F3FC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_transit_rounded,
                  color: _primary,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton(
              onPressed: _openFullItinerary,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD9F6E4),
                foregroundColor: _primary,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'View Day Itinerary',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    final displayedDescription = _showFullDescription
        ? _description
        : '${_description.substring(0, 146)}...';

    return _sectionCard(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About This Activity',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            displayedDescription,
            style: const TextStyle(
              fontSize: 13,
              height: 1.8,
              color: Color(0xFF505B60),
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () {
              setState(() {
                _showFullDescription = !_showFullDescription;
              });
            },
            child: Text(
              _showFullDescription ? 'Read Less' : 'Read More',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Location & Navigation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
            ),
            const Icon(
              Icons.directions_walk_rounded,
              size: 14,
              color: _primary,
            ),
            const SizedBox(width: 4),
            const Text(
              '12 min walk',
              style: TextStyle(
                fontSize: 10,
                color: _primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Nine Arch Bridge',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Demodara, Ella, Badulla District, Sri Lanka',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF59666C),
          ),
        ),
        const SizedBox(height: 12),
        const _LocationMapPreview(),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 43,
          child: ElevatedButton(
            onPressed: _openMaps,
            style: ElevatedButton.styleFrom(
              backgroundColor: _softBlue,
              foregroundColor: _primary,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.turn_right_rounded,
                  size: 16,
                ),
                SizedBox(width: 7),
                Text(
                  'Open in Maps',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalNotes() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5FC),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.edit_note_rounded,
                size: 15,
                color: _primary,
              ),
              SizedBox(width: 5),
              Text(
                'PERSONAL NOTES (PRIVATE)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _primary,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Text(
              _personalNotes,
              style: const TextStyle(
                fontSize: 13,
                height: 1.7,
                color: Color(0xFF505B60),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCost() {
    return _sectionCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: const BoxDecoration(
              color: Color(0xFFB1F5EA),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: _primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ESTIMATED COST',
                  style: TextStyle(
                    fontSize: 10,
                    color: _muted,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'LKR 1,500',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
                Text(
                  'Entrance ticket',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64727A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _LocationMapPreview extends StatelessWidget {
  const _LocationMapPreview();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: double.infinity,
        height: 144,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _MapPatternPainter(),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFF087568),
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Viewpoint North Trail',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF173B4A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..color = const Color(0xFFD9E9D9);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      background,
    );

    final green = Paint()
      ..color = const Color(0xFFBBD8C2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.2),
      48,
      green,
    );

    canvas.drawCircle(
      Offset(size.width * 0.87, size.height * 0.8),
      65,
      green,
    );

    final road = Paint()
      ..color = const Color(0xFFF5F0D9)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final thinRoad = Paint()
      ..color = const Color(0xFFB5C9B5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path1 = Path()
      ..moveTo(-10, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.15,
        size.width * 0.62,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.83,
        size.height * 0.85,
        size.width + 10,
        size.height * 0.2,
      );

    final path2 = Path()
      ..moveTo(size.width * 0.25, -10)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.5,
        size.width * 0.25,
        size.height + 10,
      );

    final path3 = Path()
      ..moveTo(size.width * 0.72, -10)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.4,
        size.width * 0.92,
        size.height + 10,
      );

    canvas.drawPath(path1, road);
    canvas.drawPath(path2, thinRoad);
    canvas.drawPath(path3, thinRoad);

    final riverPaint = Paint()
      ..color = const Color(0xFF9BC9D2)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final river = Path()
      ..moveTo(0, size.height * 0.15)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.4,
        size.width * 0.55,
        size.height * 0.05,
        size.width,
        size.height * 0.55,
      );

    canvas.drawPath(river, riverPaint);

    final smallRoad = Paint()
      ..color = const Color(0xFFD0C9A9)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(0, size.height * (0.15 + i * 0.2))
        ..quadraticBezierTo(
          size.width * 0.5,
          size.height * (0.35 + i * 0.08),
          size.width,
          size.height * (0.1 + i * 0.18),
        );

      canvas.drawPath(path, smallRoad);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
