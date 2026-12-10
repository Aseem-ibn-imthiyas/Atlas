
import 'dart:io';
import 'dart:async';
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
import 'package:atlas/l10n/app_localizations.dart';
import 'package:atlas/shared/widgets/connection_status_badge.dart';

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
  StreamSubscription<List<Map<String, dynamic>>>? _tripsSubscription;

  String _selectedFilter = 'Upcoming';

  List<Map<String, dynamic>> _trips = [];
  bool _isLoading = true;
  String? _errorMessage;


  @override
  void initState() {
    super.initState();
    _listenToTrips();
  }

  void _listenToTrips() {
    _tripsSubscription?.cancel();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    _tripsSubscription = _tripService.watchTrips().listen(
          (trips) {
        if (!mounted) return;

        setState(() {
          _trips = trips;
          _isLoading = false;
          _errorMessage = null;
        });
      },
      onError: (error) {
        if (!mounted) return;

        setState(() {
          _errorMessage = error.toString();
          _isLoading = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _tripsSubscription?.cancel();
    super.dispose();
  }


  DateTime _getDate(Map<String, dynamic> trip, String field) {
    final value = trip[field];

    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;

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

  String _localizedFilter(
      AppLocalizations l10n,
      String filter,
      ) {
    switch (filter) {
      case 'All':
        return l10n.tripAll;
      case 'Upcoming':
        return l10n.tripUpcoming;
      case 'Ongoing':
        return l10n.tripOngoing;
      case 'Completed':
        return l10n.tripCompleted;
      default:
        return filter;
    }
  }

  Future<void> _deleteTrip(Map<String, dynamic> trip) async {
    final l10n = AppLocalizations.of(context)!;

    final tripName =
        trip['tripName']?.toString() ?? l10n.untitledTrip;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          backgroundColor: _tripSurface(dialogContext),
          title: Text(
            dialogL10n.deleteTripTitle,
            style: TextStyle(
              color: _tripPrimaryText(dialogContext),
            ),
          ),
          content: Text(
            dialogL10n.deleteTripConfirmation(tripName),
            style: TextStyle(
              color: _tripSecondaryText(dialogContext),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: Text(dialogL10n.cancel),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: Text(
                dialogL10n.delete,
                style: const TextStyle(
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tripDeletedSuccessfully),
          behavior: SnackBarBehavior.floating,
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tripDeletedSuccessfully),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotDeleteTrip(e.toString())),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);
    final l10n = AppLocalizations.of(context)!;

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

                      /*if (mounted) {
                        _loadTrips();
                      }*/
                    },
                  ),

                  const SizedBox(height: 16),

                  const SizedBox(
                    width: double.infinity,
                    child: ConnectionStatusBadge(),
                  ),

                  const SizedBox(height: 16),

                  TripSummaryCards(
                    upcomingCount: _countTrips('Upcoming'),
                    ongoingCount: _countTrips('Ongoing'),
                    completedCount: _countTrips('Completed'),
                  ),
                  const SizedBox(height: 24),
                  TripFilterTabs(
                    selectedFilter: _selectedFilter,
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
                            l10n.couldNotLoadTrips,
                            style: TextStyle(
                              color: _tripPrimaryText(context),
                            ),
                          ),
                          TextButton(
                            /*onPressed: _loadTrips,*/
                            onPressed: _listenToTrips,
                            child: Text(l10n.tryAgain),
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
                                l10n.noTripsFound(
                                  _localizedFilter(
                                    l10n,
                                    _selectedFilter,
                                  ),
                                ),
                                textAlign: TextAlign.center,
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
                          padding: const EdgeInsets.only(bottom: 14),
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

                              /*if (mounted) {
                                _loadTrips();
                              }*/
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
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.myTrips,
                style: TextStyle(
                  color: _tripPrimaryText(context),
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.myTripsSubtitle,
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
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.flight_takeoff_rounded,
            count: upcomingCount.toString(),
            label: l10n.tripUpcoming,
            iconBackground: const Color(0xFFD5EFFB),
            iconColor: const Color(0xFF267B9F),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _SummaryCard(
            icon: Icons.explore_outlined,
            count: ongoingCount.toString(),
            label: l10n.tripOngoing,
            iconBackground: const Color(0xFFBDF4ED),
            iconColor: const Color(0xFF159B8E),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _SummaryCard(
            icon: Icons.verified_outlined,
            count: completedCount.toString(),
            label: l10n.tripCompleted,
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
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  const TripFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  State<TripFilterTabs> createState() => _TripFilterTabsState();
}

class _TripFilterTabsState extends State<TripFilterTabs> {
  final List<String> _filters = [
    'All',
    'Upcoming',
    'Ongoing',
    'Completed',
  ];

  String _localizedFilter(
      AppLocalizations l10n,
      String filter,
      ) {
    switch (filter) {
      case 'All':
        return l10n.tripAll;
      case 'Upcoming':
        return l10n.tripUpcoming;
      case 'Ongoing':
        return l10n.tripOngoing;
      case 'Completed':
        return l10n.tripCompleted;
      default:
        return filter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
        separatorBuilder: (_, _) => const SizedBox(width: 3),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = widget.selectedFilter == filter;

          return GestureDetector(
            onTap: () => widget.onFilterChanged(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.secondary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                _localizedFilter(l10n, filter),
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

  String _localizedStatus(AppLocalizations l10n) {
    switch (status) {
      case 'Upcoming':
        return l10n.tripUpcoming;
      case 'Ongoing':
        return l10n.tripOngoing;
      case 'Completed':
        return l10n.tripCompleted;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final startDate = _getDate('startDate');
    final endDate = _getDate('endDate');

    final duration = endDate.difference(startDate).inDays + 1;

    final tripName =
        trip['tripName']?.toString() ?? l10n.untitledTrip;
    final destination = trip['destination']?.toString() ?? '';
    final district =
        trip['destinationDistrict']?.toString() ?? '';
    final tripType = trip['tripType']?.toString() ?? l10n.travel;

    final statusColor = status == 'Ongoing'
        ? const Color(0xFF087F70)
        : status == 'Completed'
        ? const Color(0xFF267B9F)
        : const Color(0xFF159B8E);

    final coverImagePath = trip['coverImage']?.toString();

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
                tooltip: l10n.tripOptions,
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
                      label: l10n.viewDetails,
                      textColor: _tripPrimaryText(context),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: _MenuItem(
                      icon: Icons.edit_outlined,
                      label: l10n.editTrip,
                      textColor: _tripPrimaryText(context),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: _MenuItem(
                      icon: Icons.delete_outline_rounded,
                      label: l10n.deleteTrip,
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
                      '${duration == 1 ? l10n.day : l10n.days}',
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
                  _localizedStatus(l10n),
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

// ============================================================
// MENU ITEM
// ============================================================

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
