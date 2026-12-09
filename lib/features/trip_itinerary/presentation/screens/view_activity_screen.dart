import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:atlas/core/services/activity_service.dart';
import 'package:atlas/core/services/trip_service.dart';

class ViewActivityScreen extends StatefulWidget {
  final String activityId;

  const ViewActivityScreen({
    super.key,
    required this.activityId,
  });

  @override
  State<ViewActivityScreen> createState() => _ViewActivityScreenState();
}

class _ViewActivityScreenState extends State<ViewActivityScreen> {
  static const Color _primary = Color(0xFF087568);
  static const Color _navy = Color(0xFF102D38);
  static const Color _muted = Color(0xFF75838A);

  String _tripName = 'Loading trip...';

  bool _showFullDescription = false;
  bool _isLoading = true;
  String? _loadError;

  String _name = '';
  String _category = 'Activity';
  String _location = '';
  String _description = '';
  String _status = 'Planned';
  String _startTime = '';
  String _endTime = '';
  String _duration = '';
  String _cost = '0';
  String _tripId = '';
  int _day = 1;

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    try {
      final activity = await ActivityService().getActivity(
        widget.activityId,
      );

      final tripId = activity['tripId']?.toString() ?? '';

      Map<String, dynamic>? trip;

      if (tripId.isNotEmpty) {
        try {
          trip = await TripService().getTrip(tripId);
        } catch (_) {
          // Keep activity details available if trip loading fails.
        }
      }

      if (!mounted) return;

      final startTime = activity['startTime']?.toString() ?? '';
      final endTime = activity['endTime']?.toString() ?? '';

      setState(() {
        _name = activity['name']?.toString() ?? '';
        _category = activity['category']?.toString() ?? 'Activity';
        _location = activity['location']?.toString() ?? '';
        _description = activity['description']?.toString() ?? '';
        _status = activity['status']?.toString() ?? 'Planned';
        _startTime = startTime;
        _endTime = endTime;
        _duration = _calculateDuration(startTime, endTime);
        _cost = activity['cost']?.toString() ?? '0';
        _tripId = tripId;
        _tripName = trip?['tripName']?.toString() ?? 'Trip not found';
        _day = (activity['day'] as num?)?.toInt() ?? 1;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadError = 'Unable to load activity details.';
        _isLoading = false;
      });
    }
  }

  int? _timeToMinutes(String value) {
    try {
      final parts = value.trim().split(' ');
      final timeParts = parts[0].split(':');

      int hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      if (parts.length > 1) {
        final period = parts[1].toUpperCase();

        if (period == 'PM' && hour != 12) {
          hour += 12;
        } else if (period == 'AM' && hour == 12) {
          hour = 0;
        }
      }

      return hour * 60 + minute;
    } catch (_) {
      return null;
    }
  }

  String _calculateDuration(String start, String end) {
    final startMinutes = _timeToMinutes(start);
    final endMinutes = _timeToMinutes(end);

    if (startMinutes == null || endMinutes == null) {
      return 'Not specified';
    }

    final difference = endMinutes - startMinutes;

    if (difference <= 0) {
      return 'Not specified';
    }

    final hours = difference ~/ 60;
    final minutes = difference % 60;

    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';

    return '${hours}h ${minutes}m';
  }

  void _openFullItinerary() {
    context.push(
      '/trip-itinerary',
      extra: _tripId,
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
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            color: _primary,
          ),
        ),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 45,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                Text(_loadError!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _loadError = null;
                    });
                    _loadActivity();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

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
                child: Row(
                  children: [
                    const Icon(
                      Icons.photo_camera_outlined,
                      size: 12,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _category,
                      style: const TextStyle(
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
        Text(
          _name,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: _navy,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 16,
              color: _primary,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _location.isEmpty
                    ? 'Location not specified'
                    : _location,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF536067),
                ),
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
              'Activity date',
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
              label: _status,
              background: const Color(0xFF9BF0E2),
              foreground: const Color(0xFF006F63),
              icon: Icons.circle,
            ),
            const SizedBox(width: 8),
            _informationBadge(
              label: _duration,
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
                'Activity timing',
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'START TIME',
                      style: TextStyle(
                        fontSize: 10,
                        color: _muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _startTime,
                      style: const TextStyle(
                        fontSize: 16,
                        color: _navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      _duration,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Divider(
                      color: _primary,
                      thickness: 1.2,
                      height: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'END TIME',
                      style: TextStyle(
                        fontSize: 10,
                        color: _muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _endTime,
                      style: const TextStyle(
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
                  'Calculated activity duration',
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
              Expanded(
                child:Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Associated Trip',
                      style: TextStyle(
                        fontSize: 11,
                        color: _muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _tripName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Day $_day',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF59666C),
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
    final displayedDescription = _showFullDescription ||
        _description.length <= 146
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
        const Text(
          'Location',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 19,
              color: _primary,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                _location.isEmpty
                    ? 'Location not specified'
                    : _location,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF59666C),
                ),
              ),
            ),
          ],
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
                'ACTIVITY DESCRIPTION',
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
            child:
            Text(
              _description.isEmpty
                  ? 'No description added.'
                  : _description,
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ESTIMATED COST',
                  style: TextStyle(
                    fontSize: 10,
                    color: _muted,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'LKR $_cost',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
                const Text(
                  'Activity estimated cost',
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
