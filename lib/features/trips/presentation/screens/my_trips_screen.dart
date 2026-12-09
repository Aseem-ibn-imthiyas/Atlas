
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:atlas/app/theme/app_colors.dart';
import 'package:atlas/app/theme/theme_provider.dart';
import 'package:atlas/shared/widgets/animated_navigation_bar.dart';
import 'package:atlas/core/services/trip_service.dart';

// ============================================================
// THEME HELPERS
// ============================================================

bool _isDarkMode(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

Color _tripSurface(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFF1B2A32)
      : Colors.white;
}

Color _tripPrimaryText(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFFF1F5F6)
      : AppColors.darkNavy;
}

Color _tripSecondaryText(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFFB0BEC5)
      : AppColors.textSecondary;
}

Color _tripBorder(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFF344750)
      : const Color(0xFFE6EFF3);
}

Color _tripSoftSurface(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFF243943)
      : const Color(0xFFEAF6FC);
}

// ============================================================
// MY TRIPS SCREEN
// ============================================================

class MyTripsScreen extends ConsumerStatefulWidget {
  const MyTripsScreen({super.key});

  @override
  ConsumerState<MyTripsScreen> createState() =>
      _MyTripsScreenState();
}

class _MyTripsScreenState extends ConsumerState<MyTripsScreen> {
  final TripService _tripService = TripService();

  String _selectedFilter = 'Upcoming';

  List<Map<String, dynamic>> _trips = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final trips = await _tripService.getTrips();

      if (!mounted) return;

      setState(() {
        _trips = trips;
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

  DateTime _getDate(Map<String, dynamic> trip, String field) {
    final value = trip[field];

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.now();
  }

  String _getTripStatus(Map<String, dynamic> trip) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final startDate = _getDate(trip, 'startDate');
    final endDate = _getDate(trip, 'endDate');

    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final end = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    );

    if (today.isBefore(start)) return 'Upcoming';
    if (today.isAfter(end)) return 'Completed';

    return 'Ongoing';
  }

  List<Map<String, dynamic>> get _filteredTrips {
    if (_selectedFilter == 'All') return _trips;

    return _trips
        .where((trip) => _getTripStatus(trip) == _selectedFilter)
        .toList();
  }

  int _countTrips(String status) {
    return _trips
        .where((trip) => _getTripStatus(trip) == status)
        .length;
  }

  Future<void> _deleteTrip(Map<String, dynamic> trip) async {
    final tripName =
        trip['tripName']?.toString() ?? 'this trip';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _tripSurface(dialogContext),
          title: Text(
            'Delete Trip?',
            style: TextStyle(
              color: _tripPrimaryText(dialogContext),
            ),
          ),
          content: Text(
            'Are you sure you want to delete $tripName?',
            style: TextStyle(
              color: _tripSecondaryText(dialogContext),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Color(0xFFE45B5B),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _tripService.deleteTrip(trip['id'].toString());

      if (!mounted) return;

      await _loadTrips();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trip deleted successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete trip: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);

    final background = isDark
        ? const Color(0xFF101C22)
        : const Color(0xFFF7FCFC);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: background,
        statusBarIconBrightness:
        isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness:
        isDark ? Brightness.dark : Brightness.light,
      ),
      child: Theme(
        data: isDark
            ? ThemeData.dark().copyWith(
          scaffoldBackgroundColor: background,
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF20AFAF),
            surface: Color(0xFF1B2A32),
          ),
        )
            : ThemeData.light(),
        child: Scaffold(
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                35,
                32,
                35,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TripsHeader(
                    onAddTrip: () async {
                      await context.push('/create-trip');

                      if (mounted) {
                        _loadTrips();
                      }
                    },
                  ),
                  const SizedBox(height: 22),
                  TripSummaryCards(
                    upcomingCount: _countTrips('Upcoming'),
                    ongoingCount: _countTrips('Ongoing'),
                    completedCount: _countTrips('Completed'),
                  ),
                  const SizedBox(height: 24),
                  TripFilterTabs(
                    onFilterChanged: (filter) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  if (_isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(35),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_errorMessage != null)
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Colors.red,
                            size: 35,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Could not load your trips.',
                            style: TextStyle(
                              color: _tripPrimaryText(context),
                            ),
                          ),
                          TextButton(
                            onPressed: _loadTrips,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    )
                  else if (_filteredTrips.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 35,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.luggage_outlined,
                                size: 42,
                                color: _tripSecondaryText(context),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No $_selectedFilter trips found.',
                                style: TextStyle(
                                  color: _tripSecondaryText(context),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ..._filteredTrips.map(
                            (trip) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: 14,
                          ),
                          child: _FirestoreTripCard(
                            trip: trip,
                            status: _getTripStatus(trip),
                            onViewDetails: () {
                              context.push(
                                '/trip-details',
                                extra: trip['id'].toString(),
                              );
                            },
                            onDelete: () => _deleteTrip(trip),
                            onEdit: () async {
                              await context.push(
                                '/edit-trip',
                                extra: trip['id'],
                              );

                              if (mounted) {
                                _loadTrips();
                              }
                            },
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const AnimatedNavigationBar(
            selectedIndex: 2,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// TRIPS HEADER
// ============================================================

class TripsHeader extends StatelessWidget {
  final VoidCallback onAddTrip;

  const TripsHeader({
    super.key,
    required this.onAddTrip,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Trips',
                style: TextStyle(
                  color: _tripPrimaryText(context),
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Your journeys, all in one place',
                style: TextStyle(
                  color: _tripSecondaryText(context),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.secondary,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor:
          AppColors.secondary.withValues(alpha: 0.25),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onAddTrip,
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
}

// ============================================================
// TRIP SUMMARY CARDS
// ============================================================

class TripSummaryCards extends StatelessWidget {
  final int upcomingCount;
  final int ongoingCount;
  final int completedCount;

  const TripSummaryCards({
    super.key,
    required this.upcomingCount,
    required this.ongoingCount,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.flight_takeoff_rounded,
            count: upcomingCount.toString(),
            label: 'Upcoming',
            iconBackground: const Color(0xFFD5EFFB),
            iconColor: const Color(0xFF267B9F),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _SummaryCard(
            icon: Icons.explore_outlined,
            count: ongoingCount.toString(),
            label: 'Ongoing',
            iconBackground: const Color(0xFFBDF4ED),
            iconColor: const Color(0xFF159B8E),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _SummaryCard(
            icon: Icons.verified_outlined,
            count: completedCount.toString(),
            label: 'Completed',
            iconBackground: const Color(0xFFD5EFFB),
            iconColor: const Color(0xFF267B9F),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final Color iconBackground;
  final Color iconColor;

  const _SummaryCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.iconBackground,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 11, 8, 10),
      decoration: BoxDecoration(
        color: _tripSoftSurface(context),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              color: _tripPrimaryText(context),
              fontSize: 24,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _tripSecondaryText(context),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TRIP FILTER TABS
// ============================================================

class TripFilterTabs extends StatefulWidget {
  final ValueChanged<String> onFilterChanged;

  const TripFilterTabs({
    super.key,
    required this.onFilterChanged,
  });

  @override
  State<TripFilterTabs> createState() =>
      _TripFilterTabsState();
}

class _TripFilterTabsState extends State<TripFilterTabs> {
  String _selectedFilter = 'Upcoming';

  final List<String> _filters = [
    'All',
    'Upcoming',
    'Ongoing',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: _tripSoftSurface(context),
        borderRadius: BorderRadius.circular(30),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 5,
          vertical: 4,
        ),
        itemCount: _filters.length,
        separatorBuilder: (_, _) =>
        const SizedBox(width: 3),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });

              widget.onFilterChanged(filter);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.secondary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : _tripSecondaryText(context),
                  fontSize: 12,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// ACTIVE JOURNEY CARD
// ============================================================

class ActiveJourneyCard extends StatelessWidget {
  const ActiveJourneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Active Journey',
                style: TextStyle(
                  color: _tripPrimaryText(context),
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Icon(
              Icons.circle,
              color: Color(0xFF087F70),
              size: 9,
            ),
            const SizedBox(width: 5),
            const Text(
              'LIVE',
              style: TextStyle(
                color: Color(0xFF087F70),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'Your journey is happening right now',
          style: TextStyle(
            color: _tripSecondaryText(context),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _tripSurface(context),
            borderRadius: BorderRadius.circular(23),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/Elle.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFBDF4E9),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Text(
                            'Day 2 of 5',
                            style: TextStyle(
                              color: Color(0xFF087F70),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Sri Lanka Grand Tour',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _tripPrimaryText(context),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: AppColors.secondary,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                'Kandy & Central Highlands',
                                style: TextStyle(
                                  color: _tripSecondaryText(context),
                                  fontSize: 10,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.more_vert_rounded,
                    color: _tripSecondaryText(context),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _tripSoftSurface(context),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Itinerary Milestones',
                          style: TextStyle(
                            color: _tripSecondaryText(context),
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '3 of 8 completed',
                          style: TextStyle(
                            color: _tripPrimaryText(context),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        value: 3 / 8,
                        minHeight: 7,
                        backgroundColor: Color(0xFFD5EAF5),
                        valueColor: AlwaysStoppedAnimation(
                          Color(0xFF087F70),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  _travellerAvatar(
                    context,
                    'YOU',
                    const Color(0xFF173B4A),
                  ),
                  Transform.translate(
                    offset: const Offset(-7, 0),
                    child: _travellerAvatar(
                      context,
                      'SL',
                      const Color(0xFF087F70),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-11, 0),
                    child: Text(
                      '+1 co-traveler',
                      style: TextStyle(
                        color: _tripSecondaryText(context),
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      _showMessage(
                        context,
                        'Trip details coming soon.',
                      );
                    },
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                    ),
                    label: const Text('Continue'),
                    iconAlignment: IconAlignment.end,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF071D29),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 37),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _travellerAvatar(
      BuildContext context,
      String label,
      Color color,
      ) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: _tripSurface(context),
          width: 2,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ============================================================
// UPCOMING ADVENTURES
// ============================================================

class UpcomingAdventures extends StatelessWidget {
  const UpcomingAdventures({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Upcoming Adventures',
                style: TextStyle(
                  color: _tripPrimaryText(context),
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All upcoming trips coming soon.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Text(
                'See All',
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        _buildFeaturedTrip(context),
      ],
    );
  }

  Widget _buildFeaturedTrip(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _tripSurface(context),
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/Nuwareliya.png',
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDF4E9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'UPCOMING',
                      style: TextStyle(
                        color: Color(0xFF087F70),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 13,
                  right: 13,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Highlands Escape',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFFBDF4E9),
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Nuwara Eliya, Sri Lanka',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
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
          Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.secondary,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '20 – 23 December 2026',
                        style: TextStyle(
                          color: _tripPrimaryText(context),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '4 Days',
                      style: TextStyle(
                        color: AppColors.secondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      color: _tripSecondaryText(context),
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '2 Travellers',
                      style: TextStyle(
                        color: _tripSecondaryText(context),
                        fontSize: 10,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () {
                        context.push('/trip-details');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.secondary,
                        side: BorderSide(
                          color: AppColors.secondary,
                        ),
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 3),
                    TripCardMenu(
                      onViewDetails: () {
                        context.push('/trip-details');
                      },
                      onDelete: () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              backgroundColor:
                              _tripSurface(dialogContext),
                              title: Text(
                                'Delete Trip?',
                                style: TextStyle(
                                  color: _tripPrimaryText(
                                    dialogContext,
                                  ),
                                ),
                              ),
                              content: Text(
                                'Are you sure you want to delete Trip?',
                                style: TextStyle(
                                  color: _tripSecondaryText(
                                    dialogContext,
                                  ),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext);
                                  },
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext);

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Trip deletion is not connected to storage yet.',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Color(0xFFE45B5B),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TRIP CARD MENU
// ============================================================

class TripCardMenu extends StatelessWidget {
  final VoidCallback? onViewDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TripCardMenu({
    super.key,
    this.onViewDetails,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Trip options',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 40,
      ),
      iconSize: 22,
      icon: Icon(
        Icons.more_vert_rounded,
        color: _tripSecondaryText(context),
      ),
      color: _tripSurface(context),
      elevation: 6,
      shadowColor: Colors.black26,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (value) {
        switch (value) {
          case 'details':
            onViewDetails?.call();
            break;
          case 'edit':
            onEdit?.call();
            break;
          case 'delete':
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'details',
          child: _MenuItem(
            icon: Icons.visibility_outlined,
            label: 'View Details',
            textColor: _tripPrimaryText(context),
          ),
        ),
        PopupMenuItem<String>(
          value: 'edit',
          child: _MenuItem(
            icon: Icons.edit_outlined,
            label: 'Edit Trip',
            textColor: _tripPrimaryText(context),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'delete',
          child: _MenuItem(
            icon: Icons.delete_outline_rounded,
            label: 'Delete Trip',
            isDestructive: true,
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDestructive;
  final Color? textColor;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.isDestructive = false,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? const Color(0xFFE45B5B)
        : (textColor ?? _tripPrimaryText(context));

    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: isDestructive ? color : AppColors.secondary,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// UPCOMING TRIP ITEM
// ============================================================

class UpcomingTripItem extends StatelessWidget {
  final String title;
  final String location;
  final String date;
  final String duration;
  final String image;
  final VoidCallback? onTap;

  const UpcomingTripItem({
    super.key,
    required this.title,
    required this.location,
    required this.date,
    required this.duration,
    required this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _tripSurface(context),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: _tripBorder(context),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        image,
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _tripPrimaryText(context),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: AppColors.secondary,
                                size: 13,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _tripSecondaryText(context),
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                color: AppColors.secondary,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  date,
                                  style: TextStyle(
                                    color: _tripSecondaryText(context),
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                              Text(
                                duration,
                                style: TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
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
            ),
            const SizedBox(width: 4),
            TripCardMenu(
              onViewDetails: () {
                context.push('/trip-details');
              },
              onEdit: () {
                context.push('/edit-trip');
              },
              onDelete: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Trip deleted successfully'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PAST JOURNEYS
// ============================================================

class PastJourneys extends StatelessWidget {
  const PastJourneys({super.key});

  static const Color _primaryColor = Color(0xFF20AFAF);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Past Journeys',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _tripPrimaryText(context),
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All past journeys'),
                  ),
                );
              },
              child: const Text(
                'See All',
                style: TextStyle(
                  color: _primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const _PastJourneyItem(
          title: 'Southern Coast Getaway',
          location: 'Galle & Unawatuna',
          date: '12 – 15 November 2026',
          image: 'assets/images/Unawattuna.png',
          rating: '4.8',
        ),
        const SizedBox(height: 12),
        const _PastJourneyItem(
          title: 'Cultural Triangle Tour',
          location: 'Sigiriya & Dambulla',
          date: '05 – 08 October 2026',
          image: 'assets/images/Sigiriya.png',
          rating: '4.9',
        ),
      ],
    );
  }
}

class _PastJourneyItem extends StatelessWidget {
  final String title;
  final String location;
  final String date;
  final String image;
  final String rating;

  const _PastJourneyItem({
    required this.title,
    required this.location,
    required this.date,
    required this.image,
    required this.rating,
  });

  static const Color _primaryColor = Color(0xFF20AFAF);
  static const Color _mutedColor = Color(0xFF82949D);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _tripSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _tripBorder(context),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              width: 82,
              height: 82,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _tripPrimaryText(context),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: _mutedColor,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: _tripSecondaryText(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 10,
                    color: _tripSecondaryText(context),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Color(0xFFFFB547),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      rating,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _tripPrimaryText(context),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Completed',
                      style: TextStyle(
                        fontSize: 10,
                        color: _primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: _tripSecondaryText(context),
            size: 22,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FIRESTORE TRIP CARD
// ============================================================

class _FirestoreTripCard extends StatelessWidget {
  final Map<String, dynamic> trip;
  final String status;
  final VoidCallback onViewDetails;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _FirestoreTripCard({
    required this.trip,
    required this.status,
    required this.onViewDetails,
    required this.onDelete,
    required this.onEdit,
  });

  DateTime _getDate(String field) {
    final value = trip[field];

    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

    return DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final startDate = _getDate('startDate');
    final endDate = _getDate('endDate');

    final duration = endDate.difference(startDate).inDays + 1;

    final tripName =
        trip['tripName']?.toString() ?? 'Untitled Trip';
    final destination =
        trip['destination']?.toString() ?? '';
    final district =
        trip['destinationDistrict']?.toString() ?? '';
    final tripType =
        trip['tripType']?.toString() ?? 'Travel';

    final statusColor = status == 'Ongoing'
        ? const Color(0xFF087F70)
        : status == 'Completed'
        ? const Color(0xFF267B9F)
        : const Color(0xFF159B8E);

    final coverImagePath =
    trip['coverImage']?.toString();

    final hasCoverImage = coverImagePath != null &&
        coverImagePath.isNotEmpty &&
        File(coverImagePath).existsSync();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _tripSurface(context),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: hasCoverImage
                    ? Image.file(
                  File(coverImagePath),
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: 58,
                  height: 58,
                  color: _tripSoftSurface(context),
                  child: Icon(
                    Icons.landscape_outlined,
                    color: AppColors.secondary,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tripName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _tripPrimaryText(context),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: AppColors.secondary,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _tripSecondaryText(context),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Trip options',
                color: _tripSurface(context),
                onSelected: (value) {
                  switch (value) {
                    case 'details':
                      onViewDetails();
                      break;
                    case 'edit':
                      onEdit();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'details',
                    child: _MenuItem(
                      icon: Icons.visibility_outlined,
                      label: 'View Details',
                      textColor: _tripPrimaryText(context),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: _MenuItem(
                      icon: Icons.edit_outlined,
                      label: 'Edit Trip',
                      textColor: _tripPrimaryText(context),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: _MenuItem(
                      icon: Icons.delete_outline_rounded,
                      label: 'Delete Trip',
                      isDestructive: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),
          Divider(
            color: _tripBorder(context),
            height: 1,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                color: AppColors.secondary,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${DateFormat('dd MMM yyyy').format(startDate)} - '
                      '${DateFormat('dd MMM yyyy').format(endDate)}',
                  style: TextStyle(
                    color: _tripPrimaryText(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                Icons.category_outlined,
                color: _tripSecondaryText(context),
                size: 15,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$tripType • $duration '
                      '${duration == 1 ? 'Day' : 'Days'}',
                  style: TextStyle(
                    color: _tripSecondaryText(context),
                    fontSize: 10,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (district.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              district,
              style: TextStyle(
                color: _tripSecondaryText(context),
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
