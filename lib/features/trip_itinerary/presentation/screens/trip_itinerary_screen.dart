
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:atlas/core/services/activity_service.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:atlas/core/services/trip_service.dart';

class TripItineraryScreen extends StatefulWidget {
  final String tripId;

  const TripItineraryScreen({
    super.key,
    required this.tripId,
  });

  @override
  State<TripItineraryScreen> createState() =>
      _TripItineraryScreenState();
}

class _TripItineraryScreenState extends State<TripItineraryScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _background = Color(0xFFF7FCFC);
  static const Color _muted = Color(0xFF82949D);
  static const Color _softBlue = Color(0xFFEAF6FD);


  final TripService _tripService = TripService();
  final ActivityService _activityService = ActivityService();

  Map<String, dynamic>? _trip;
  int _selectedDay = 1;

  bool _isLoadingTrip = true;
  bool _isLoadingActivities = true;

  String? _tripError;
  String? _activityError;

  List<_ItineraryActivity> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadTrip();
    _loadActivities();
  }

  Future<void> _loadTrip() async {
    setState(() {
      _isLoadingTrip = true;
      _tripError = null;
    });

    try {
      final trip = await _tripService.getTrip(widget.tripId);

      if (!mounted) return;

      setState(() {
        _trip = trip;
        _isLoadingTrip = false;

        if (trip == null) {
          _tripError = 'Trip not found.';
        }

        // Keep the selected day within the trip's date range.
        if (_totalDays > 0 && _selectedDay > _totalDays) {
          _selectedDay = 1;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _tripError = e.toString();
        _isLoadingTrip = false;
      });
    }
  }

  Future<void> _loadActivities() async {
    setState(() {
      _isLoadingActivities = true;
      _activityError = null;
    });

    try {
      final activities =
      await _activityService.getActivities(widget.tripId);

      if (!mounted) return;

      setState(() {
        _activities = activities.map((activity) {
          final startTime = (activity['startTime'] ?? '').toString();
          final endTime = (activity['endTime'] ?? '').toString();
          final category =
          (activity['category'] ?? 'Activity').toString();

          return _ItineraryActivity(
            id: (activity['id'] ?? '').toString(),
            day: (activity['day'] as num?)?.toInt() ?? 1,
            time: endTime.trim().isEmpty
                ? startTime
                : '$startTime – $endTime',
            duration: _calculateDuration(startTime, endTime),
            title: (activity['name'] ?? '').toString(),
            category: category,
            location: (activity['location'] ?? '').toString(),
            description: (activity['description'] ?? '').toString(),
            notes: (activity['notes'] ?? '').toString(),
            icon: _categoryIcon(category),
            status: (activity['status'] ?? 'Planned').toString(),
          );
        }).toList();

        _isLoadingActivities = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _activityError = e.toString();
        _isLoadingActivities = false;
      });
    }
  }

  DateTime? _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  DateTime? get _startDate => _readDate(_trip?['startDate']);

  DateTime? get _endDate => _readDate(_trip?['endDate']);

  int get _totalDays {
    final start = _startDate;
    final end = _endDate;

    if (start == null || end == null) return 0;

    final first = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);

    return last.difference(first).inDays + 1;
  }

  int get _completedActivities {
    return _activities.where((activity) {
      final status = activity.status.toLowerCase();
      return status == 'completed' || status == 'done';
    }).length;
  }

  List<_ItineraryActivity> get _selectedActivities {
    final result = _activities
        .where((activity) => activity.day == _selectedDay)
        .toList();

    result.sort((a, b) => a.time.compareTo(b.time));

    return result;
  }

  double get _progress {
    if (_activities.isEmpty) return 0;

    return (_completedActivities / _activities.length).clamp(0.0, 1.0);
  }

  String _getTripStatus() {
    final start = _startDate;
    final end = _endDate;

    if (start == null || end == null) return 'Not specified';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);

    if (today.isBefore(first)) return 'Upcoming';
    if (today.isAfter(last)) return 'Completed';
    return 'Ongoing';
  }

  String _formatDestination() {
    final destination = (_trip?['destination'] ?? '').toString();
    final district =
    (_trip?['destinationDistrict'] ?? '').toString();

    if (district.trim().isEmpty) return destination;

    return '$destination, $district';
  }

  String _calculateDuration(String start, String end) {
    final startTime = DateFormat('HH:mm').tryParse(start);
    final endTime = DateFormat('HH:mm').tryParse(end);

    if (startTime == null || endTime == null) return '';

    var minutes = endTime.difference(startTime).inMinutes;

    if (minutes < 0) minutes += 24 * 60;
    if (minutes == 0) return '';

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours == 0) return '$remainingMinutes min';
    if (remainingMinutes == 0) return '$hours hr';

    return '$hours hr $remainingMinutes min';
  }

  IconData _categoryIcon(String category) {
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
        return Icons.event_note_rounded;
    }
  }


  void _addActivity() async {
    await context.push(
      '/add-activity',
      extra: {
        'tripId': widget.tripId,
        'day': _selectedDay,
      },
    );

    if (mounted) {
      _loadActivities();
    }
  }


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (_isLoadingTrip) {
      return const Scaffold(
        backgroundColor: _background,
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF20AFAF),
          ),
        ),
      );
    }

    if (_tripError != null || _trip == null) {
      return Scaffold(
        backgroundColor: _background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 40,
                  color: _teal,
                ),
                const SizedBox(height: 12),
                Text(
                  _tripError ?? 'Trip not found.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: _loadTrip,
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
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildTripOverview(),
                  const SizedBox(height: 27),
                  _buildDayHeading(),
                  const SizedBox(height: 12),
                  _buildDaySelector(),
                  const SizedBox(height: 30),
                  _buildTimelineHeading(),
                  const SizedBox(height: 20),

                  if (_isLoadingActivities)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                          color: Color(0xFF20AFAF),
                        ),
                      ),
                    )
                  else if (_activityError != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Could not load activities.',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: _loadActivities,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    )
                  else if (_selectedActivities.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            'No activities planned for this day yet.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      )
                    else
                      ..._selectedActivities.map(
                            (activity) => _buildActivityItem(activity),
                      ),

                  const SizedBox(height: 24),
                  _buildDayNotes(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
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
                      'Trip Itinerary',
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
                'Your journeys, all in one place',
                style: TextStyle(
                  color: Color(0xFF555555),
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: _teal,
          borderRadius: BorderRadius.circular(50),
          child: InkWell(
            onTap: _addActivity,
            borderRadius: BorderRadius.circular(50),
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 27,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // TRIP OVERVIEW

  Widget _buildTripOverview() {
    final tripName = (_trip?['tripName'] ?? 'Untitled Trip').toString();
    final destination = _formatDestination();
    final coverImage = (_trip?['coverImage'] ?? '').toString();

    final start = _startDate;
    final end = _endDate;

    final dateText = start != null && end != null
        ? '${DateFormat('dd MMM yyyy').format(start)} – ${DateFormat('dd MMM yyyy').format(end)}'
        : 'Trip dates not set';

    final totalActivities = _activities.length;
    final status = _getTripStatus();

    final hasLocalImage =
        coverImage.isNotEmpty && File(coverImage).existsSync();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: hasLocalImage
                    ? Image.file(
                  File(coverImage),
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _tripImagePlaceholder(),
                )
                    : _tripImagePlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tripName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: _navy,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4F4F0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(
                              color: _teal,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: _teal,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            destination.isEmpty
                                ? 'Destination not set'
                                : destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: _muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      dateText,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _navy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _isLoadingActivities ? 0 : _progress,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFDDEFF7),
                    valueColor: const AlwaysStoppedAnimation(_teal),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Day $_selectedDay of $_totalDays',
                style: const TextStyle(
                  color: _teal,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _smallTag(
                '$_totalDays ${_totalDays == 1 ? 'Day' : 'Days'}',
              ),
              const SizedBox(width: 6),
              _smallTag(
                '$totalActivities ${totalActivities == 1 ? 'Activity' : 'Activities'}',
              ),
              const SizedBox(width: 6),
              _smallTag('$_completedActivities Completed'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tripImagePlaceholder() {
    return Container(
      width: 76,
      height: 76,
      color: _softBlue,
      child: const Icon(
        Icons.landscape_outlined,
        size: 30,
        color: _teal,
      ),
    );
  }

  Widget _smallTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: _softBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _navy,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // DAY SELECTOR

  Widget _buildDayHeading() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'SELECT DAY',
          style: TextStyle(
            color: Color(0xFF46545A),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        Text(
          'View All ($_totalDays)',
          style: const TextStyle(
            color: _teal,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDaySelector() {
    final start = _startDate;

    if (start == null || _totalDays <= 0) {
      return const Text(
        'Trip dates are not available.',
        style: TextStyle(
          color: _muted,
          fontSize: 12,
        ),
      );
    }

    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _totalDays,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final dayNumber = index + 1;
          final date = start.add(Duration(days: index));
          final selected = _selectedDay == dayNumber;

          final count = _activities
              .where((activity) => activity.day == dayNumber)
              .length;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDay = dayNumber;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 92,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: selected ? _teal : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: selected
                    ? null
                    : Border.all(
                  color: const Color(0xFFEDF1F3),
                ),
                boxShadow: selected
                    ? [
                  BoxShadow(
                    color: _teal.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Day $dayNumber',
                    style: TextStyle(
                      fontSize: 10,
                      color: selected ? Colors.white70 : _navy,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('dd MMM').format(date),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : _navy,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF36A99A)
                          : _softBlue,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      '$count ${count == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        fontSize: 9,
                        color: selected ? Colors.white : _navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // TIMELINE HEADING

  Widget _buildTimelineHeading() {
    final start = _startDate;

    final dayDate = start?.add(
      Duration(days: _selectedDay - 1),
    );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Day $_selectedDay',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dayDate == null
                    ? '${_selectedActivities.length} Activities Planned'
                    : '${DateFormat('EEEE, dd MMMM yyyy').format(dayDate)} · ${_selectedActivities.length} Activities Planned',
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF68777D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  // ACTIVITY TIMELINE

  Widget _buildActivityItem(_ItineraryActivity activity) {
    final isCompleted = activity.status == 'Completed';
    final isInProgress = activity.status.startsWith('In Progress');

    final markerColor = isCompleted
        ? _teal
        : isInProgress
        ? const Color(0xFFBDF4E9)
        : _softBlue;

    final iconColor = isCompleted
        ? Colors.white
        : isInProgress
        ? _teal
        : const Color(0xFF477D82);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 43,
            child: Column(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: markerColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: markerColor.withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    activity.icon,
                    color: iconColor,
                    size: 19,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: const Color(0xFFD5E9F2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _buildActivityCard(
                activity,
                isCompleted,
                isInProgress,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(
      _ItineraryActivity activity,
      bool isCompleted,
      bool isInProgress,
      ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 10, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  activity.duration.isEmpty
                      ? activity.time
                      : '${activity.time} • ${activity.duration}',
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                iconSize: 19,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: Color(0xFF46545A),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'details':
                      context.push('/view-activity/${activity.id}');
                      break;

                    case 'edit':
                      context
                          .push('/edit-activity/${activity.id}')
                          .then((_) => _loadActivities());
                      break;

                    case 'delete':
                      _confirmDeleteActivity(activity);
                      break;
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'details',
                    child: Text('View Details'),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Activity'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete Activity',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Text(
            activity.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 9),

          // Activity information panel
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDEFF7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    activity.icon,
                    color: _teal,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.category,
                        style: const TextStyle(
                          color: Color(0xFF167D94),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: _muted,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              activity.location.isEmpty
                                  ? 'Location not specified'
                                  : activity.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF68777D),
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 9),

          Text(
            activity.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF53636A),
              fontSize: 10,
              height: 1.55,
            ),
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildStatusBadge(
                    activity.status,
                    isCompleted,
                    isInProgress,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/view-activity/${activity.id}',
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  isInProgress ? 'Trail Map △' : 'Details ›',
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(
      String status,
      bool isCompleted,
      bool isInProgress,
      ) {
    final background = isCompleted
        ? const Color(0xFFBDF4E9)
        : isInProgress
        ? const Color(0xFF071E27)
        : const Color(0xFFDDEFFA);

    final foreground = isCompleted
        ? _teal
        : isInProgress
        ? Colors.white
        : const Color(0xFF477D82);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCompleted || isInProgress) ...[
            Icon(
              isCompleted
                  ? Icons.check_circle
                  : Icons.circle,
              size: 7,
              color: foreground,
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              status,
              style: TextStyle(
                color: foreground,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteActivity(
      _ItineraryActivity activity,
      ) async {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Activity?'),
          content: Text(
            'Are you sure you want to delete "${activity.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                try {
                  await ActivityService().deleteActivity(activity.id);

                  if (!mounted) return;

                  await _loadActivities();

                  _showMessage('Activity deleted successfully.');
                } catch (e) {
                  if (!mounted) return;

                  _showMessage('Failed to delete activity: $e');
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  // DAY NOTES

  Widget _buildDayNotes() {
    final dayNotes = _selectedActivities
        .where((activity) => activity.notes.trim().isNotEmpty)
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note_rounded,
                color: _teal,
                size: 20,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Day $_selectedDay Notes',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (dayNotes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _softBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'No notes have been added to activities for this day.',
                style: TextStyle(
                  color: Color(0xFF53636A),
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            )
          else
            ...dayNotes.map(
                  (activity) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _softBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.title,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      activity.notes,
                      style: const TextStyle(
                        color: Color(0xFF53636A),
                        fontSize: 10,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ItineraryActivity {
  final int day;
  final String time;
  final String duration;
  final String title;
  final String category;
  final String location;
  final String description;
  final String notes;
  final IconData icon;
  final String status;
  final String id;

  const _ItineraryActivity({
    required this.day,
    required this.time,
    required this.duration,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.notes,
    required this.icon,
    required this.status,
    required this.id,
  });
}
