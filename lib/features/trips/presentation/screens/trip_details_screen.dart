import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:atlas/core/services/trip_service.dart';
import 'package:atlas/core/services/activity_service.dart';



class TripDetailsScreen extends StatefulWidget {
  final String tripId;

  const TripDetailsScreen({
    super.key,
    required this.tripId,
  });

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  final TripService _tripService = TripService();

  Map<String, dynamic>? _trip;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTrip();
  }

  Future<void> _loadTrip() async {
    try {
      final trip = await _tripService.getTrip(widget.tripId);

      if (!mounted) return;

      setState(() {
        _trip = trip;
        _isLoading = false;
        _errorMessage = trip == null ? 'Trip not found.' : null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _getTripStatus(Map<String, dynamic> trip) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final start = (trip['startDate'] as Timestamp).toDate();
    final end = (trip['endDate'] as Timestamp).toDate();

    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);

    if (today.isBefore(startDate)) return 'Upcoming';
    if (today.isAfter(endDate)) return 'Completed';
    return 'Ongoing';
  }

  String _formatDestination(Map<String, dynamic> trip) {
    final destination = (trip['destination'] ?? '').toString();
    final district = (trip['destinationDistrict'] ?? '').toString();

    if (district.trim().isEmpty) return destination;

    return '$destination, $district';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF7FCFC),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF20AFAF),
          ),
        ),
      );
    }

    if (_errorMessage != null || _trip == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7FCFC),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 42,
                  color: Color(0xFF168B9A),
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage ?? 'Trip not found.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _loadTrip();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final trip = _trip!;
    final status = _getTripStatus(trip);
    final destination = _formatDestination(trip);

    final startDate = (trip['startDate'] as Timestamp).toDate();

    final coverImage = (trip['coverImage'] ?? '').toString();
    final notes = (trip['notes'] ?? '').toString().trim();
    final updatedAt = trip['updatedAt'];

    final travellingWith =
    (trip['travellingWith'] ?? 'Not specified').toString();

    final travellerCount = travellingWith == 'Partner'
        ? '2 Travelers'
        : travellingWith == 'Solo'
        ? '1 Traveler'
        : 'Travel group';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FCFC),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TripDetailsHeader(),
              const SizedBox(height: 32),

              TripHeroCard(
                image: coverImage,
                location: destination,
                status: status,
              ),

              const SizedBox(height: 18),

              TripInformation(
                tripName: (trip['tripName'] ?? '').toString(),
                destination: destination,
                description: (trip['description'] ?? '').toString(),
                tripType: (trip['tripType'] ?? '').toString(),
              ),

              const SizedBox(height: 14),

              TripItinerary(
                tripId: widget.tripId,
                startDate: (trip['startDate'] as Timestamp).toDate(),
                endDate: (trip['endDate'] as Timestamp).toDate(),
                onViewFullItinerary: () {
                  context.push(
                    '/trip-itinerary',
                    extra: widget.tripId,
                  );
                },
                onAddActivity: (day) {
                  context.push(
                    '/add-activity',
                    extra: {
                      'tripId': widget.tripId,
                      'day': day,
                    },
                  );
                },
              ),

              const SizedBox(height: 24),

              TripTravelDetails(
                travellingWith: travellingWith,
                tripStyle: (trip['tripType'] ?? 'Not specified').toString(),
                travellerCount: travellerCount,
              ),

              const SizedBox(height: 24),

              TripNotesCard(
                notes: notes.isEmpty
                    ? 'No additional notes added.'
                    : notes,
                lastUpdated: updatedAt is Timestamp
                    ? 'Last updated ${DateFormat('dd MMM yyyy').format(updatedAt.toDate())}'
                    : 'Trip created ${DateFormat('dd MMM yyyy').format(startDate)}',
              ),

              const SizedBox(height: 24),

              TripMemories(
                onMemoryTap: () {
                  _showMessage(
                    context,
                    'Journal entry details coming soon.',
                  );
                },
                onOpenJournal: () {
                  _showMessage(
                    context,
                    'Travel Journal coming soon.',
                  );
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await context.push(
                      '/edit-trip',
                      extra: widget.tripId,
                    );

                    if (mounted) {
                      setState(() {
                        _isLoading = true;
                      });
                      await _loadTrip();
                    }
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                  ),
                  label: const Text('Edit This Trip'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF087F70),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class TripDetailsHeader extends StatelessWidget {
  const TripDetailsHeader({super.key});

  @override
  Widget build(BuildContext context) {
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
            const Expanded(
              child: Text(
                'View Trip Details',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'View your adventure details',
          style: TextStyle(color: Color(0xFF555555), fontSize: 15),
        ),
      ],
    );
  }
}

class TripHeroCard extends StatelessWidget {
  final String image;
  final String location;
  final String status;

  const TripHeroCard({
    super.key,
    required this.image,
    required this.location,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final hasLocalImage = image.isNotEmpty && File(image).existsSync();

    return Container(
      height: 196,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        image: DecorationImage(
          image: hasLocalImage
              ? FileImage(File(image))
              : const AssetImage('assets/images/Sigiriya.png')
          as ImageProvider,
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.12),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.68),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 13,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.circle,
                    size: 7,
                    color: Color(0xFF20AFAF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    status,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF173B4A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 13,
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF7AF0DC),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TripInformation extends StatelessWidget {
  final String tripName;
  final String destination;
  final String description;
  final String tripType;
  final String tripCategory;
  final VoidCallback? onShare;

  const TripInformation({
    super.key,
    this.tripName = 'Ella Adventure',
    this.destination = 'Ella, Badulla District, Sri Lanka',
    this.description =
    'A relaxing trip to explore the beautiful hill country of Sri Lanka, misty tea trails, colonial railway viaducts, and scenic mountain waterfalls.',
    this.tripType = 'Adventure',
    this.tripCategory = 'Highland Circuit',
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _categoryChip(tripType, const Color(0xFF7AE8D8)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                tripName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF173B4A),
                  letterSpacing: -0.5,
                ),
              ),
            ),
            Material(
              color: const Color(0xFFEAF6FD),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onShare ??
                        () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Share trip coming soon.')),
                    ),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.share_outlined,
                      size: 19, color: Color(0xFF168B9A)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(Icons.location_on_outlined,
                size: 16, color: Color(0xFF20AFAF)),
            const SizedBox(width: 3),
            Expanded(
              child: Text(
                destination,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF168B9A),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          description,
          style: const TextStyle(
              fontSize: 12, height: 1.55, color: Color(0xFF68777D)),
        ),
      ],
    );
  }

  Widget _categoryChip(String label, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: Color(0xFF477D82),
        ),
      ),
    );
  }
}

class TripProgressCard extends StatelessWidget {
  final int completedActivities;
  final int totalActivities;

  const TripProgressCard({
    super.key,
    this.completedActivities = 3,
    this.totalActivities = 8,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalActivities <= 0
        ? 0.0
        : (completedActivities / totalActivities).clamp(0.0, 1.0);
    final percentage = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.checklist_rounded,
                  size: 16, color: Color(0xFF168B9A)),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Trip Progress',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF173B4A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$completedActivities / $totalActivities',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF168B7F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFDCEEF5),
              valueColor:
              const AlwaysStoppedAnimation<Color>(Color(0xFF087F70)),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$completedActivities activities completed',
                  style: const TextStyle(
                      fontSize: 10, color: Color(0xFF82949D))),
              Text('$percentage% complete',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF168B7F),
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class ItineraryDaySelector extends StatelessWidget {
  final int selectedDay;
  final ValueChanged<int> onDaySelected;
  final DateTime startDate;
  final int totalDays;

  const ItineraryDaySelector({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
    required this.startDate,
    required this.totalDays,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalDays, (index) {
        final day = index + 1;
        final date = startDate.add(Duration(days: index));
        final selected = selectedDay == day;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == totalDays - 1 ? 0 : 5,
            ),
            child: InkWell(
              onTap: () => onDaySelected(day),
              borderRadius: BorderRadius.circular(15),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 3,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF087F70)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    if (!selected)
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'DAY $day',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? Colors.white70
                            : const Color(0xFF82949D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM dd').format(date),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : const Color(0xFF173B4A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class ItineraryActivityItem extends StatelessWidget {
  final String time;
  final String category;
  final String title;
  final String description;
  final String status;

  const ItineraryActivityItem({
    super.key,
    required this.time,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
  });

  IconData _categoryIcon() {
    switch (category.toLowerCase()) {
      case 'sightseeing':
        return Icons.landscape_outlined;
      case 'hiking':
      case 'adventure':
        return Icons.hiking_rounded;
      case 'food':
      case 'food & dining':
        return Icons.restaurant_outlined;
      case 'nature':
        return Icons.eco_outlined;
      case 'travel':
        return Icons.train_rounded;
      default:
        return Icons.place_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDone = status.toLowerCase() == 'done';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF0F3F4)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _categoryIcon(),
              size: 20,
              color: const Color(0xFF168B9A),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$time  •  $category',
                  style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF168B7F),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF173B4A),
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
                      height: 1.3,
                      color: Color(0xFF82949D),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 7),
          Column(
            children: [
              Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  color: isDone
                      ? const Color(0xFF7AE8D8)
                      : const Color(0xFFEAF6FD),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : Icons.schedule_rounded,
                  size: 15,
                  color: isDone
                      ? const Color(0xFF087F70)
                      : const Color(0xFF168B9A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                status,
                style: TextStyle(
                  fontSize: 9,
                  color: isDone
                      ? const Color(0xFF168B7F)
                      : const Color(0xFF82949D),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class TripItinerary extends StatefulWidget {
  final String tripId;
  final DateTime startDate;
  final DateTime endDate;
  final VoidCallback? onViewFullItinerary;
  final ValueChanged<int>? onAddActivity;

  const TripItinerary({
    super.key,
    required this.tripId,
    required this.startDate,
    required this.endDate,
    this.onViewFullItinerary,
    this.onAddActivity,
  });

  @override
  State<TripItinerary> createState() => _TripItineraryState();
}

class _TripItineraryState extends State<TripItinerary> {
  final ActivityService _activityService = ActivityService();

  int _selectedDay = 1;
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _activities = [];

  int get _totalDays {
    final start = DateTime(
      widget.startDate.year,
      widget.startDate.month,
      widget.startDate.day,
    );

    final end = DateTime(
      widget.endDate.year,
      widget.endDate.month,
      widget.endDate.day,
    );

    return end.difference(start).inDays + 1;
  }

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  @override
  void didUpdateWidget(covariant TripItinerary oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tripId != widget.tripId) {
      _selectedDay = 1;
      _loadActivities();
    }
  }

  Future<void> _loadActivities() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _activityService.getActivities(widget.tripId);

      if (!mounted) return;

      setState(() {
        _activities = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _selectedDayActivities {
    return _activities.where((activity) {
      final day = (activity['day'] as num?)?.toInt() ?? 1;
      return day == _selectedDay;
    }).toList()
      ..sort((a, b) {
        final timeA = (a['startTime'] ?? '').toString();
        final timeB = (b['startTime'] ?? '').toString();
        return timeA.compareTo(timeB);
      });
  }

  String _formatTime(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Time not set';
    }

    final time = value.toString().trim();

    // Keep already formatted times as they are.
    if (time.toUpperCase().contains('AM') ||
        time.toUpperCase().contains('PM')) {
      return time;
    }

    // Convert HH:mm into a readable 12-hour time.
    final parsed = DateFormat('HH:mm').tryParse(time);

    if (parsed != null) {
      return DateFormat('hh:mm a').format(parsed);
    }

    return time;
  }

  String _formatDayDate(int day) {
    final date = widget.startDate.add(Duration(days: day - 1));
    return DateFormat('EEEE, dd MMM yyyy').format(date);
  }

  void _openFullItinerary() {
    if (widget.onViewFullItinerary != null) {
      widget.onViewFullItinerary!();
    }
  }

  void _addActivity() {
    if (widget.onAddActivity != null) {
      widget.onAddActivity!(_selectedDay);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activities = _selectedDayActivities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your Itinerary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF173B4A),
              ),
            ),
            TextButton(
              onPressed: _openFullItinerary,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                children: [
                  Text(
                    'Full Timeline',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF168B7F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: Color(0xFF168B7F),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'Your planned activities for each day',
          style: TextStyle(
            fontSize: 10,
            color: Color(0xFF82949D),
          ),
        ),
        const SizedBox(height: 13),

        if (_totalDays > 0)
          ItineraryDaySelector(
            selectedDay: _selectedDay,
            onDaySelected: (day) {
              setState(() => _selectedDay = day);
            },
            startDate: widget.startDate,
            totalDays: _totalDays,
          ),

        const SizedBox(height: 16),

        Row(
          children: [
            const Icon(
              Icons.circle,
              size: 9,
              color: Color(0xFF087F70),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Day $_selectedDay · ${_formatDayDate(_selectedDay)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF173B4A),
                ),
              ),
            ),
            Text(
              '${activities.length} ${activities.length == 1 ? 'Activity' : 'Activities'}',
              style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF82949D),
              ),
            ),
          ],
        ),

        const SizedBox(height: 7),

        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 25),
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF20AFAF),
              ),
            ),
          )
        else if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Column(
              children: [
                Text(
                  'Could not load activities.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF82949D),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _loadActivities,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          )
        else if (activities.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 22,
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    size: 28,
                    color: Color(0xFF82949D),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No activities planned for this day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF82949D),
                    ),
                  ),
                ],
              ),
            )
          else
            ...activities.map((activity) {
              final startTime = _formatTime(activity['startTime']);
              final endTime = activity['endTime']?.toString() ?? '';

              final time = endTime.trim().isEmpty
                  ? startTime
                  : '$startTime - ${_formatTime(endTime)}';

              return ItineraryActivityItem(
                time: time,
                category: (activity['category'] ?? 'Activity').toString(),
                title: (activity['name'] ?? 'Untitled Activity').toString(),
                description:
                (activity['description'] ?? activity['location'] ?? '')
                    .toString(),
                status: (activity['status'] ?? 'Planned').toString(),
              );
            }),

        const SizedBox(height: 13),

        SizedBox(
          width: double.infinity,
          height: 43,
          child: ElevatedButton(
            onPressed: _openFullItinerary,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF061E27),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('View Full Itinerary'),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        Center(
          child: TextButton.icon(
            onPressed: _addActivity,
            icon: const Icon(
              Icons.add,
              size: 17,
              color: Color(0xFF168B7F),
            ),
            label: Text(
              'Add Activity to Day $_selectedDay',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF168B7F),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}


class TripDestinations extends StatelessWidget {
  final VoidCallback? onDestinationTap;
  final VoidCallback? onAddDestination;

  const TripDestinations({super.key, this.onDestinationTap, this.onAddDestination});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Destinations',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF173B4A),
            )),
        const SizedBox(height: 3),
        const Text('Places included in your journey',
            style: TextStyle(fontSize: 10, color: Color(0xFF82949D))),
        const SizedBox(height: 12),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onDestinationTap ??
                    () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Destination details coming soon.')),
                ),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0F3F4)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('assets/images/Elle.png',
                        width: 54, height: 58, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('Ella',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF173B4A),
                                )),
                            const SizedBox(width: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF7AE8D8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Main Stop',
                                  style: TextStyle(
                                      fontSize: 8, color: Color(0xFF087F70))),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        const Text('Badulla District · Nature & Peaks',
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF82949D))),
                        const SizedBox(height: 5),
                        const Text('4 days planned · 8 locations',
                            style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF168B7F),
                              fontWeight: FontWeight.w500,
                            )),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      size: 21, color: Color(0xFF68777D)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: onAddDestination ??
                    () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Add destination coming soon.')),
                ),
            icon: const Icon(Icons.add_location_alt_outlined, size: 16),
            label: const Text('Add Another Destination'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEAF6FD),
              foregroundColor: const Color(0xFF168B7F),
              side: BorderSide.none,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }
}

class TripTravelDetails extends StatelessWidget {
  final String travellingWith;
  final String tripStyle;
  final String travellerCount;

  const TripTravelDetails({
    super.key,
    this.travellingWith = 'Partner',
    this.tripStyle = 'Adventure',
    this.travellerCount = '2 Travelers',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Travel Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF173B4A),
            )),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _detailCard(
                icon: Icons.groups_outlined,
                label: 'Travelling With',
                value: travellingWith,
                subtitle: travellerCount,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _detailCard(
                icon: Icons.explore_outlined,
                label: 'Trip Style',
                value: tripStyle,
                subtitle: 'Selected trip style',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _detailCard({
    required IconData icon,
    required String label,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF0F3F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: const Color(0xFF168B7F)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF68777D))),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF173B4A),
              )),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 10, color: Color(0xFF82949D))),
        ],
      ),
    );
  }
}

class TripNotesCard extends StatelessWidget {
  final String notes;
  final String lastUpdated;

  const TripNotesCard({
    super.key,
    this.notes =
    'Remember to bring comfortable trail hiking shoes, lightweight rain jacket, and camera charger for dawn at Nine Arch Bridge. Pre-book train tickets at Ella station for the return journey to Kandy.',
    this.lastUpdated = 'Last updated 2 days ago',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Trip Notes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF173B4A),
            )),
        const SizedBox(height: 3),
        const Text('Important details for your journey',
            style: TextStyle(fontSize: 10, color: Color(0xFF82949D))),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF0F3F4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                        color: Color(0xFFEAF6FD), shape: BoxShape.circle),
                    child: const Icon(Icons.sticky_note_2_outlined,
                        size: 16, color: Color(0xFF168B9A)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(notes,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.65,
                          color: Color(0xFF52656D),
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(lastUpdated,
                    style: const TextStyle(
                        fontSize: 9, color: Color(0xFF82949D))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TripMemories extends StatelessWidget {
  final VoidCallback? onOpenJournal;
  final VoidCallback? onMemoryTap;

  const TripMemories({super.key, this.onOpenJournal, this.onMemoryTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trip Memories',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF173B4A),
                    )),
                SizedBox(height: 3),
                Text('Capture moments that matter',
                    style: TextStyle(
                        fontSize: 10, color: Color(0xFF82949D))),
              ],
            ),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF7AE8D8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('1 Entry',
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF087F70),
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        ),
        const SizedBox(height: 13),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            onTap: onMemoryTap ??
                    () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Journal entry details coming soon.')),
                ),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFF0F3F4)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.asset('assets/images/Elle.png',
                        width: 52, height: 52, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('12 Dec 2026 · 07:15 AM',
                            style: TextStyle(
                              fontSize: 9,
                              color: Color(0xFF168B9A),
                              fontWeight: FontWeight.w500,
                            )),
                        SizedBox(height: 4),
                        Text('A Beautiful Morning in Ella',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF173B4A),
                            )),
                        SizedBox(height: 4),
                        Text('Misty morning sunrise over Nine Arch...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 9, color: Color(0xFF82949D))),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF82949D), size: 21),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton.icon(
            onPressed: onOpenJournal ??
                    () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Travel Journal coming soon.')),
                ),
            icon: const Icon(Icons.auto_stories_outlined, size: 16),
            label: const Text('Open Travel Journal'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEAF6FD),
              foregroundColor: const Color(0xFF168B7F),
              side: BorderSide.none,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }
}

// Retained for use if the optional date summary is enabled later.
class TripDateSummary extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;

  TripDateSummary({
    super.key,
    DateTime? startDate,
    DateTime? endDate,
  })  : startDate = startDate ?? DateTime(2026, 12, 12),
        endDate = endDate ?? DateTime(2026, 12, 15);

  int get _days => endDate.difference(startDate).inDays + 1;
  int get _nights => endDate.difference(startDate).inDays;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final difference = DateTime(startDate.year, startDate.month, startDate.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: const BoxDecoration(
                    color: Color(0xFFEAF6FD), shape: BoxShape.circle),
                child: const Icon(Icons.calendar_month_outlined,
                    color: Color(0xFF168B9A), size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${DateFormat('dd MMM').format(startDate)} – ${DateFormat('dd MMM yyyy').format(endDate)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF173B4A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text('Dates confirmed • High Season',
                        style: TextStyle(
                            fontSize: 10, color: Color(0xFF82949D))),
                  ],
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F4FC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('$_days Days · $_nights Nights',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF477D82),
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6FD),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 15, color: Color(0xFF168B9A)),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    difference > 0
                        ? 'Your adventure begins in $difference days!'
                        : difference == 0
                        ? 'Your adventure begins today!'
                        : 'Your adventure has started!',
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF477D82)),
                  ),
                ),
                const Text('Light rainwear!',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF168B9A),
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
