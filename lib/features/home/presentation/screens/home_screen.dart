
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:atlas/l10n/app_localizations.dart';
import '../../../../shared/widgets/animated_navigation_bar.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/services/saved_places_service.dart';
import 'package:atlas/shared/widgets/connection_status_badge.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SavedPlacesService _savedPlacesService = SavedPlacesService();

  late final Stream<List<Map<String, dynamic>>> _tripsStream;
  late final Stream<List<Map<String, dynamic>>> _destinationsStream;
  late final Stream<List<Map<String, dynamic>>> _savedPlacesStream;
  late final Stream<List<Map<String, dynamic>>> _journalStream;

  @override
  void initState() {
    super.initState();

    final user = _auth.currentUser;

    _destinationsStream = _firestore
        .collection('destinations')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });

    if (user != null) {
      _tripsStream = _firestore
          .collection('trips')
          .where('userId', isEqualTo: user.uid)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            ...doc.data(),
          };
        }).toList();
      });

      _savedPlacesStream =
          _savedPlacesService.getSavedDestinations();

      _journalStream = _firestore
          .collection('journal_entries')
          .where('userId', isEqualTo: user.uid)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            ...doc.data(),
          };
        }).toList();
      });
    } else {
      _tripsStream = Stream.value([]);
      _savedPlacesStream = Stream.value([]);
      _journalStream = Stream.value([]);
    }
  }

  DateTime? _toDate(dynamic value) {
    if (value == null) return null;

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }

  String _formatDate(dynamic value) {
    final date = _toDate(value);
    final l10n = AppLocalizations.of(context)!;

    if (date == null) return l10n.dateNotSet;

    return DateFormat(
      'd MMM yyyy',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
  }

  String _formatShortDate(dynamic value) {
    final date = _toDate(value);
    final l10n = AppLocalizations.of(context)!;

    if (date == null) return l10n.upcomingAdventure;

    return DateFormat(
      'd MMM',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
  }

  List<Map<String, dynamic>> _sortByDate(
      List<Map<String, dynamic>> items,
      String field,
      ) {
    final results = List<Map<String, dynamic>>.from(items);

    results.sort((a, b) {
      final dateA = _toDate(a[field]);
      final dateB = _toDate(b[field]);

      return (dateA ?? DateTime(2000))
          .compareTo(dateB ?? DateTime(2000));
    });

    return results;
  }

  Map<String, dynamic>? _getNextTrip(
      List<Map<String, dynamic>> trips,
      ) {
    final now = DateTime.now();

    final upcoming = trips.where((trip) {
      final startDate = _toDate(trip['startDate']);
      final endDate = _toDate(trip['endDate']);

      return startDate != null &&
          !startDate.isBefore(DateTime(now.year, now.month, now.day)) &&
          (endDate == null || !endDate.isBefore(now));
    }).toList();

    if (upcoming.isEmpty) return null;

    return _sortByDate(upcoming, 'startDate').first;
  }

  String _userName() {
    final displayName = _auth.currentUser?.displayName;

    if (displayName != null && displayName.trim().isNotEmpty) {
      return displayName.trim().split(' ').first;
    }

    final email = _auth.currentUser?.email;

    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }

    return 'Traveller';
  }

  String _imageUrl(dynamic value) {
    if (value is String && value.startsWith('http')) {
      return value;
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeProvider);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _tripsStream,
      builder: (context, tripSnapshot) {
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: _destinationsStream,
          builder: (context, destinationSnapshot) {
            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: _savedPlacesStream,
              builder: (context, savedSnapshot) {
                return StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _journalStream,
                  builder: (context, journalSnapshot) {
                    final trips = tripSnapshot.data ?? [];
                    final destinations = destinationSnapshot.data ?? [];
                    final savedPlaces = savedSnapshot.data ?? [];
                    final journalEntries = journalSnapshot.data ?? [];

                    final nextTrip = _getNextTrip(trips);

                    final isLoading =
                        tripSnapshot.connectionState ==
                            ConnectionState.waiting ||
                            destinationSnapshot.connectionState ==
                                ConnectionState.waiting ||
                            savedSnapshot.connectionState ==
                                ConnectionState.waiting ||
                            journalSnapshot.connectionState ==
                                ConnectionState.waiting;

                    return AnnotatedRegion<SystemUiOverlayStyle>(
                      value: SystemUiOverlayStyle(
                        statusBarColor: isDarkMode
                            ? const Color(0xFF101C22)
                            : const Color(0xFFF7FCFC),
                        statusBarIconBrightness:
                        isDarkMode ? Brightness.light : Brightness.dark,
                        statusBarBrightness:
                        isDarkMode ? Brightness.dark : Brightness.light,
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          brightness: isDarkMode
                              ? Brightness.dark
                              : Brightness.light,
                          scaffoldBackgroundColor: isDarkMode
                              ? const Color(0xFF101C22)
                              : const Color(0xFFF7FCFC),
                        ),
                        child: Scaffold(
                          backgroundColor: isDarkMode
                              ? const Color(0xFF101C22)
                              : const Color(0xFFF7FCFC),
                          body: SafeArea(
                            child: isLoading
                                ? const Center(
                              child: CircularProgressIndicator(),
                            )
                                : SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                35, 32, 35, 24,
                              ),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  HomeHeader(
                                    userName: _userName(),
                                  ),
                                  const SizedBox(height: 16),

                                  const SizedBox(
                                    width: double.infinity,
                                    child: ConnectionStatusBadge(),
                                  ),
                                  const SizedBox(height: 16),

                                  NextAdventureCard(
                                    trip: nextTrip,
                                    destinations: destinations,
                                    formatDate: _formatDate,
                                    imageUrl: _imageUrl,
                                  ),
                                  const SizedBox(height: 24),

                                  DestinationSection(
                                    destinations: destinations,
                                    savedPlaces: savedPlaces,
                                    imageUrl: _imageUrl,
                                    onToggleSaved: _toggleSaved,
                                  ),
                                  const SizedBox(height: 24),

                                  SavedPlacesSection(
                                    places: savedPlaces,
                                    imageUrl: _imageUrl,
                                  ),
                                  const SizedBox(height: 24),

                                  TravelOverview(
                                    totalTrips: trips.length,
                                    upcomingTrips: trips.where((trip) {
                                      final date =
                                      _toDate(trip['startDate']);

                                      if (date == null) return false;

                                      final now = DateTime.now();

                                      return !date.isBefore(
                                        DateTime(
                                          now.year,
                                          now.month,
                                          now.day,
                                        ),
                                      );
                                    }).length,
                                    savedCount: savedPlaces.length,
                                    journalCount: journalEntries.length,
                                  ),
                                  const SizedBox(height: 24),

                                  TravelMemories(
                                    entries: journalEntries,
                                    imageUrl: _imageUrl,
                                    formatDate: _formatShortDate,
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                          bottomNavigationBar:
                          const AnimatedNavigationBar(
                            selectedIndex: 0,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _toggleSaved(
      Map<String, dynamic> destination,
      bool isSaved,
      ) async {
    final id = destination['id']?.toString();

    if (id == null || id.isEmpty) return;

    try {
      if (isSaved) {
        await _savedPlacesService.removeDestination(id);
      } else {
        await _savedPlacesService.saveDestination(id);
      }

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSaved
                ? l10n.removedFromSavedPlaces
                : l10n.addedToSavedPlaces,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.unableToUpdateSavedPlaces),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

// --------------------------------------------------
// HOME HEADER
// --------------------------------------------------


class HomeHeader extends StatelessWidget {
  final String userName;

  const HomeHeader({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'ATLAS.',
              style: TextStyle(
                color: context.homePrimaryText,
                fontSize: 25,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),

            const Spacer(),

            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.homeCard,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.homeBorder,
                ),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  context.push('/notifications');
                },
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: context.homePrimaryText,
                  size: 21,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        Text(
          l10n.helloUser(userName),
          style: TextStyle(
            color: context.homePrimaryText,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          l10n.homeSubtitle,
          style: TextStyle(
            color: context.homeSecondaryText,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}



// --------------------------------------------------
// NEXT ADVENTURE CARD
// --------------------------------------------------

class NextAdventureCard extends StatelessWidget {
  final Map<String, dynamic>? trip;
  final List<Map<String, dynamic>> destinations;
  final String Function(dynamic) formatDate;
  final String Function(dynamic) imageUrl;

  const NextAdventureCard({
    super.key,
    required this.trip,
    required this.destinations,
    required this.formatDate,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasTrip = trip != null;

    final destinationName =
        trip?['destination']?.toString() ?? l10n.yourNextDestination;

    final tripName =
        trip?['tripName']?.toString() ?? destinationName;

    final matchingDestinations = destinations.where((item) {
      return (item['name']?.toString().toLowerCase() ?? '') ==
          destinationName.toLowerCase();
    }).toList();

    final destination = matchingDestinations.isEmpty
        ? null
        : matchingDestinations.first;

    final coverImage = hasTrip
        ? (imageUrl(trip?['coverImage']).isNotEmpty
        ? imageUrl(trip?['coverImage'])
        : imageUrl(destination?['imageUrl']))
        : '';

    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF173B4A),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: hasTrip
                ? (coverImage.isNotEmpty
                ? Image.network(
              coverImage,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.asset(
                'assets/images/Elle.png',
                fit: BoxFit.cover,
              ),
            )
                : Image.asset(
              'assets/images/Elle.png',
              fit: BoxFit.cover,
            ))
                : Image.asset(
              'assets/images/Elle.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.12),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hasTrip
                        ? l10n.upcomingTrip
                        : l10n.yourNextAdventure,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasTrip ? tripName : l10n.readyToExplore,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hasTrip
                            ? '$destinationName • ${formatDate(trip?['startDate'])}'
                            : l10n.createTripStartPlanning,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _tripButton(
                        context,
                        label: hasTrip ? l10n.viewTrip : l10n.explore,
                        onPressed: () {
                          if (hasTrip) {
                            context.push(
                              '/trip-details',
                              extra: trip!['id'],
                            );
                          } else {
                            context.push('/explore');
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _tripButton(
                        context,
                        label: hasTrip ? l10n.itinerary : l10n.myTrips,
                        onPressed: () {
                          if (hasTrip) {
                            context.push(
                              '/trip-itinerary',
                              extra: trip!['id'],
                            );
                          } else {
                            context.push('/trips');
                          }
                        },
                      ),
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

  Widget _tripButton(
      BuildContext context, {
        required String label,
        required VoidCallback onPressed,
      }) {
    return SizedBox(
      height: 34,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.darkNavy,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// DESTINATION SECTION
// --------------------------------------------------

class DestinationSection extends StatelessWidget {
  final List<Map<String, dynamic>> destinations;
  final List<Map<String, dynamic>> savedPlaces;
  final String Function(dynamic) imageUrl;
  final Future<void> Function(Map<String, dynamic>, bool) onToggleSaved;

  const DestinationSection({
    super.key,
    required this.destinations,
    required this.savedPlaces,
    required this.imageUrl,
    required this.onToggleSaved,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = List<Map<String, dynamic>>.from(destinations);

    items.sort((a, b) {
      final featuredA = a['isFeatured'] == true ? 1 : 0;
      final featuredB = b['isFeatured'] == true ? 1 : 0;

      if (featuredA != featuredB) {
        return featuredB.compareTo(featuredA);
      }

      final popularA = a['isPopular'] == true ? 1 : 0;
      final popularB = b['isPopular'] == true ? 1 : 0;

      return popularB.compareTo(popularA);
    });

    final savedIds = savedPlaces
        .map((place) => place['id']?.toString())
        .whereType<String>()
        .toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.exploreDestinations,
                style: TextStyle(
                  color: context.homePrimaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/explore'),
              child: Text(
                l10n.seeAll,
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          SizedBox(
            height: 120,
            child: Center(
              child: Text(
                l10n.noDestinationsAvailable,
                style: TextStyle(
                  color: context.homeSecondaryText,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 292,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 10),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final destination = items[index];
                final id = destination['id']?.toString() ?? '';
                final isSaved = savedIds.contains(id);

                return _destinationCard(
                  context,
                  destination,
                  isSaved,
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _destinationCard(
      BuildContext context,
      Map<String, dynamic> destination,
      bool isSaved,
      ) {
    final l10n = AppLocalizations.of(context)!;

    final id = destination['id']?.toString() ?? '';
    final name = destination['name']?.toString() ?? l10n.destination;

    final category = destination['category']?.toString() ??
        l10n.categoryDestination;

    final location = destination['location']?.toString() ?? '';
    final rating = (destination['rating'] ?? 0).toString();

    final description = destination['description']?.toString() ??
        l10n.discoverBeautifulDestination;

    return GestureDetector(
      onTap: () {
        if (id.isNotEmpty) {
          context.push('/destination-details/$id');
        }
      },
      child: Container(
        width: 300,
        height: 280,
        decoration: BoxDecoration(
          color: context.homeCard,
          borderRadius: BorderRadius.circular(24),
          border: context.isHomeDark
              ? Border.all(color: context.homeBorder)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.isHomeDark ? 0.14 : 0.06,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 190,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl(destination['imageUrl']),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: context.homeImagePlaceholder,
                      child: Icon(
                        Icons.landscape_outlined,
                        size: 40,
                        color: context.isHomeDark
                            ? const Color(0xFF38C6C7)
                            : const Color(0xFF087F70),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF173B4A)
                            .withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: _FavouriteButton(
                      initialValue: isSaved,
                      onTap: () {
                        onToggleSaved(destination, isSaved);
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.homePrimaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFF00796B),
                          size: 19,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          rating,
                          style: const TextStyle(
                            color: Color(0xFF00796B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      location.isNotEmpty ? location : description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.homeSecondaryText,
                        fontSize: 14,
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

// --------------------------------------------------
// SAVED PLACES SECTION
// --------------------------------------------------

class SavedPlacesSection extends StatelessWidget {
  final List<Map<String, dynamic>> places;
  final String Function(dynamic) imageUrl;

  const SavedPlacesSection({
    super.key,
    required this.places,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.yourSavedPlaces,
                style: TextStyle(
                  color: context.homePrimaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/saved-places'),
              child: Text(
                l10n.seeAll,
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (places.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: context.homeCard,
              borderRadius: BorderRadius.circular(18),
              border: context.isHomeDark
                  ? Border.all(color: context.homeBorder)
                  : null,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  color: AppColors.secondary,
                  size: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.noSavedPlaces,
                  style: TextStyle(
                    color: context.homePrimaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.saveDestinationsHint,
                  style: TextStyle(
                    color: context.homeSecondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 265,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: places.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final place = places[index];

                return _savedPlaceCard(context, place);
              },
            ),
          ),
      ],
    );
  }

  Widget _savedPlaceCard(
      BuildContext context,
      Map<String, dynamic> place,
      ) {
    final l10n = AppLocalizations.of(context)!;

    final id = place['id']?.toString() ?? '';
    final name = place['name']?.toString() ?? l10n.destination;
    final location = place['location']?.toString() ?? '';

    return GestureDetector(
      onTap: () {
        if (id.isNotEmpty) {
          context.push('/destination-details/$id');
        }
      },
      child: Container(
        width: 270,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.homeCard,
          borderRadius: BorderRadius.circular(24),
          border: context.isHomeDark
              ? Border.all(color: context.homeBorder)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.isHomeDark ? 0.14 : 0.06,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 145,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.network(
                      imageUrl(place['imageUrl']),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: context.homeImagePlaceholder,
                        child: Icon(
                          Icons.landscape_outlined,
                          color: context.isHomeDark
                              ? const Color(0xFF38C6C7)
                              : const Color(0xFF087F70),
                          size: 35,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _FavouriteButton(
                      initialValue: true,
                      onTap: () async {
                        try {
                          await SavedPlacesService()
                              .removeDestination(id);
                        } catch (_) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.unableToRemoveSavedPlace,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.homePrimaryText,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.homeSecondaryText,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// FAVOURITE BUTTON
// --------------------------------------------------

class _FavouriteButton extends StatefulWidget {
  final bool initialValue;
  final VoidCallback? onTap;

  const _FavouriteButton({
    this.initialValue = false,
    this.onTap,
  });

  @override
  State<_FavouriteButton> createState() =>
      _FavouriteButtonState();
}

class _FavouriteButtonState extends State<_FavouriteButton> {
  late bool isFavourite;

  @override
  void initState() {
    super.initState();
    isFavourite = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant _FavouriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      isFavourite = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.homeCard.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!();
          } else {
            setState(() {
              isFavourite = !isFavourite;
            });
          }
        },
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            isFavourite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color: isFavourite
                ? Colors.red
                : context.homePrimaryText,
            size: 23,
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TRAVEL OVERVIEW
// --------------------------------------------------

class TravelOverview extends StatelessWidget {
  final int totalTrips;
  final int upcomingTrips;
  final int savedCount;
  final int journalCount;

  const TravelOverview({
    super.key,
    required this.totalTrips,
    required this.upcomingTrips,
    required this.savedCount,
    required this.journalCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final statistics = [
      {
        'title': l10n.totalTrips,
        'value': totalTrips.toString().padLeft(2, '0'),
        'icon': Icons.luggage_outlined,
        'color': const Color(0xFF20AFAF),
      },
      {
        'title': l10n.upcoming,
        'value': upcomingTrips.toString().padLeft(2, '0'),
        'icon': Icons.calendar_month_outlined,
        'color': const Color(0xFF41AE7E),
      },
      {
        'title': l10n.placesSaved,
        'value': savedCount.toString().padLeft(2, '0'),
        'icon': Icons.bookmark_border_rounded,
        'color': const Color(0xFFE5A642),
      },
      {
        'title': l10n.journalEntries,
        'value': journalCount.toString().padLeft(2, '0'),
        'icon': Icons.menu_book_outlined,
        'color': const Color(0xFF8B79C6),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.travelOverview,
          style: TextStyle(
            color: context.homePrimaryText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 13),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: statistics.length,
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.85,
          ),
          itemBuilder: (context, index) {
            final stat = statistics[index];
            final color = stat['color'] as Color;

            return Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: context.homeCard,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: context.homeBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      stat['icon'] as IconData,
                      color: color,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          stat['value'] as String,
                          style: TextStyle(
                            color: context.homePrimaryText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          stat['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.homeSecondaryText,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// --------------------------------------------------
// TRAVEL MEMORIES
// --------------------------------------------------

class TravelMemories extends StatelessWidget {
  final List<Map<String, dynamic>> entries;
  final String Function(dynamic) imageUrl;
  final String Function(dynamic) formatDate;

  const TravelMemories({
    super.key,
    required this.entries,
    required this.imageUrl,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final sortedEntries = List<Map<String, dynamic>>.from(entries);

    sortedEntries.sort((a, b) {
      final dateA = _dateValue(a['createdAt'] ?? a['date']);
      final dateB = _dateValue(b['createdAt'] ?? b['date']);

      return dateB.compareTo(dateA);
    });

    final latest = sortedEntries.isEmpty ? null : sortedEntries.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.travelMemories,
                style: TextStyle(
                  color: context.homePrimaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/journal'),
              child: Text(
                l10n.seeAll,
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (latest == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.homeCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.homeBorder),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.secondary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.noTravelMemories,
                        style: TextStyle(
                          color: context.homePrimaryText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.createJournalHint,
                        style: TextStyle(
                          color: context.homeSecondaryText,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          GestureDetector(
            onTap: () {
              final journalId = latest['id']?.toString();

              if (journalId != null && journalId.isNotEmpty) {
                context.push('/journal-entry-details/$journalId');
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: context.homeCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.homeBorder),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _memoryImage(
                      context,
                      latest['coverImage']?.toString() ?? '',
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          latest['title']?.toString() ??
                              l10n.myTravelExperience,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.homePrimaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: AppColors.secondary,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                latest['location']?.toString() ??
                                    l10n.locationNotSpecified,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.homeSecondaryText,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          latest['story']?.toString() ??
                              latest['description']?.toString() ??
                              l10n.memoryFromJourney,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.homeSecondaryText,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              color: AppColors.secondary,
                              size: 12,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formatDate(
                                latest['date'] ?? latest['createdAt'],
                              ),
                              style: TextStyle(
                                color: AppColors.secondary,
                                fontSize: 10,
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
      ],
    );
  }

  static int _dateValue(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    } else if (value is String) {
      date = DateTime.tryParse(value);
    }

    return date?.millisecondsSinceEpoch ?? 0;
  }

  Widget _memoryImage(BuildContext context, String path) {
    if (path.isEmpty) {
      return _memoryPlaceholder(context);
    }

    final file = File(path);

    if (!file.existsSync()) {
      return _memoryPlaceholder(context);
    }

    return Image.file(
      file,
      width: 95,
      height: 115,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _memoryPlaceholder(context),
    );
  }

  Widget _memoryPlaceholder(BuildContext context) {
    return Container(
      width: 95,
      height: 115,
      color: context.homeImagePlaceholder,
      child: Icon(
        Icons.photo_outlined,
        color: AppColors.secondary,
        size: 30,
      ),
    );
  }
}

// --------------------------------------------------
// HOME DARK MODE COLOURS
// --------------------------------------------------

extension HomeThemeColors on BuildContext {
  bool get isHomeDark =>
      Theme.of(this).brightness == Brightness.dark;

  Color get homeBackground => isHomeDark
      ? const Color(0xFF101C22)
      : const Color(0xFFF7FCFC);

  Color get homeCard => isHomeDark
      ? const Color(0xFF1B2A32)
      : Colors.white;

  Color get homePrimaryText => isHomeDark
      ? const Color(0xFFF1F5F6)
      : const Color(0xFF173B4A);

  Color get homeSecondaryText => isHomeDark
      ? const Color(0xFFB0BEC5)
      : const Color(0xFF71858A);

  Color get homeBorder => isHomeDark
      ? const Color(0xFF344750)
      : const Color(0xFFE3EEEE);

  Color get homeImagePlaceholder => isHomeDark
      ? const Color(0xFF263A43)
      : const Color(0xFFEAF6FD);
}
