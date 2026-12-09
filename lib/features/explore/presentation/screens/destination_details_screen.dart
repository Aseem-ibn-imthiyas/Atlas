
import 'package:flutter/material.dart';
import 'package:atlas/app/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:atlas/core/services/destination_service.dart';
import 'package:atlas/core/services/saved_places_service.dart';

class DestinationDetailsScreen extends StatefulWidget {
  final String destinationId;

  const DestinationDetailsScreen({
    super.key,
    required this.destinationId,
  });

  @override
  State<DestinationDetailsScreen> createState() =>
      _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState
    extends State<DestinationDetailsScreen> {
  bool _isFavourite = false;
  bool _isSaved = false;
  bool _isExpanded = false;

  static const Color _background = Color(0xFFEAF6FB);
  static const Color _cardColor = Color(0xFFE8F4FB);

  final DestinationService _destinationService = DestinationService();



  final SavedPlacesService _savedPlacesService = SavedPlacesService();

  late Future<Map<String, dynamic>?> _destinationFuture;

  @override
  void initState() {
    super.initState();

    _destinationFuture = _destinationService.getDestinationById(
      widget.destinationId,
    );

    _loadSavedStatus();
  }

  Future<void> _loadSavedStatus() async {
    try {
      final isSaved = await _savedPlacesService.isDestinationSaved(
        widget.destinationId,
      );

      if (!mounted) return;

      setState(() {
        _isSaved = isSaved;
      });
    } catch (error) {
      debugPrint('Failed to load saved status: $error');
    }
  }


  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _destinationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: _background,
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: _background,
            body: Center(
              child: Text('Failed to load destination: ${snapshot.error}'),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Scaffold(
            backgroundColor: _background,
            body: Center(
              child: Text('Destination not found.'),
            ),
          );
        }

        final destination = snapshot.data!;

        return Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            top: false,
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      _buildHero(destination),
                      Padding(
                        padding: const EdgeInsets.only(top: 265),
                        child: _buildContent(destination),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  // --------------------------------------------------
  // HERO IMAGE
  // --------------------------------------------------

  Widget _buildHero(Map<String, dynamic> destination) {
    return SizedBox(
      height: 290,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            destination['imageUrl'] ?? '',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: _cardColor,
                child: const Icon(Icons.image_not_supported_outlined),
              );
            },
          ),

          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.25),
                  Colors.transparent,
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // Status bar style spacing and controls
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 14,
            right: 14,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _heroButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () {
                    context.go('/explore');
                  },
                ),
                Row(
                  children: [
                    _heroButton(
                      icon: Icons.share_rounded,
                      onTap: () {
                        _showMessage('Share destination coming soon.');
                      },
                    ),
                    const SizedBox(width: 9),
                    _heroButton(
                      icon: _isFavourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: _isFavourite
                          ? Colors.red
                          : AppColors.secondary,
                      onTap: () {
                        setState(() {
                          _isFavourite = !_isFavourite;
                        });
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

  Widget _heroButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF173B4A),
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MAIN CONTENT
  // --------------------------------------------------

  Widget _buildContent(Map<String, dynamic> destination) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Color(0xFFF4FAFD),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
          bottom: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDestinationInfo(destination),
                const SizedBox(height: 8),
                _buildVisitInformation(destination),
                const SizedBox(height: 22),
                _buildAbout(destination),
                const SizedBox(height: 23),
                _buildGallery(destination),
                const SizedBox(height: 24),
                _buildThingsToSee(destination),
                const SizedBox(height: 23),
                _buildThingsToDo(destination),
                const SizedBox(height: 22),
                _buildBestSeason(destination),
                const SizedBox(height: 23),
                _buildPlanYourVisit(destination),
                const SizedBox(height: 23),
                _buildLocationMap(destination),
                const SizedBox(height: 23),
                _buildNearbyPlaces(destination),
                const SizedBox(height: 23),
                _buildTravelTips(destination),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // DESTINATION INFORMATION
  // --------------------------------------------------

  Widget _buildDestinationInfo(Map<String, dynamic> destination) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _badge(
              destination['category'] ?? 'Destination',
              const Color(0xFFCBF7EF),
              const Color(0xFF168F83),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          destination['name'] ?? 'Unknown Destination',
          style: TextStyle(
            color: AppColors.darkNavy,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(
              Icons.star_rounded,
              color: Color(0xFFFFB52E),
              size: 17,
            ),
            const SizedBox(width: 3),
            Text(
              (destination['rating'] ?? 0.0).toString(),
              style: TextStyle(
                color: AppColors.darkNavy,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '(1.8k reviews)',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 7),
            const Text('•'),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                destination['location'] ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'A remarkable ancient fortress rising 200 metres above emerald jungle landscapes, crowned by centuries of royal engineering.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _badge(String text, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // VISIT INFORMATION
  // --------------------------------------------------

  Widget _buildVisitInformation(Map<String, dynamic> destination) {
    final visitInfo =
        destination['visitInfo'] as Map<String, dynamic>? ?? {};

    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 3.1,
      children: [
        _InfoCard(
          icon: Icons.access_time_rounded,
          label: 'VISIT TIME',
          value: visitInfo['visitTime'] ?? 'Not available',
        ),
        _InfoCard(
          icon: Icons.explore_outlined,
          label: 'EXPERIENCE',
          value: visitInfo['experience'] ?? 'Not available',
        ),
        _InfoCard(
          icon: Icons.directions_walk_rounded,
          label: 'DIFFICULTY',
          value: visitInfo['difficulty'] ?? 'Not available',
        ),
        _InfoCard(
          icon: Icons.wb_sunny_outlined,
          label: 'BEST FOR',
          value: visitInfo['bestFor'] ?? 'Not available',
        ),
      ],
    );
  }


  // --------------------------------------------------
  // ABOUT THIS PLACE
  // --------------------------------------------------

  Widget _buildAbout(Map<String, dynamic> destination) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('About This Place'),
        const SizedBox(height: 7),
        Text(
          destination['description'] ?? 'No description available.',
          maxLines: _isExpanded ? null : 3,
          overflow: _isExpanded
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Text(
            _isExpanded ? 'Read less ↑' : 'Read more →',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // PHOTO GALLERY
  // --------------------------------------------------


  Widget _buildGallery(Map<String, dynamic> destination) {
    final photos = (destination['gallery'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Photos', 'View All (${photos.length})'),
        const SizedBox(height: 10),
        SizedBox(
          height: 115,
          child: photos.isEmpty
              ? const Center(
            child: Text('No photos available'),
          )
              : ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            separatorBuilder: (_, _) =>
            const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final photo = photos[index];

              return ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.network(
                  photo['imageUrl'] ?? '',
                  width: 135,
                  height: 115,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 135,
                      height: 115,
                      color: _cardColor,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  // --------------------------------------------------
  // THINGS TO SEE
  // --------------------------------------------------

  Widget _buildThingsToSee(Map<String, dynamic> destination) {
    final places = (destination['thingsToSee'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Things to See', 'View All'),
        const SizedBox(height: 3),
        Text(
          'Discover the highlights of this destination',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 10),
        ...places.map((place) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.network(
                    place['imageUrl'] ?? '',
                    width: 48,
                    height: 49,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 48,
                        height: 49,
                        color: Colors.white,
                        child: const Icon(Icons.image_not_supported_outlined),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place['title'] ?? '',
                        style: TextStyle(
                          color: AppColors.darkNavy,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        place['subtitle'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 9,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 11,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            place['time'] ?? '',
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
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }


  // --------------------------------------------------
  // THINGS TO DO
  // --------------------------------------------------


  Widget _buildThingsToDo(Map<String, dynamic> destination) {
    final activities = (destination['thingsToDo'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    final iconMap = <String, IconData>{
      'camera': Icons.camera_alt_outlined,
      'hiking': Icons.hiking_rounded,
      'account_balance': Icons.account_balance_outlined,
      'park': Icons.park_outlined,
      'directions_walk': Icons.directions_walk_rounded,
      'history': Icons.history_rounded,
      'self_improvement': Icons.self_improvement_rounded,
      'train': Icons.train_rounded,
      'landscape': Icons.landscape_outlined,
      'binoculars': Icons.visibility_outlined,
      'directions_car': Icons.directions_car_outlined,
      'shopping_bag': Icons.shopping_bag_outlined,
      'restaurant': Icons.restaurant_outlined,
      'beach_access': Icons.beach_access_rounded,
      'pool': Icons.pool_rounded,
      'directions_boat': Icons.directions_boat_rounded,
      'local_cafe': Icons.local_cafe_outlined,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Things to Do'),
        Text(
          'Make the most of your visit',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: activities.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
          ),
          itemBuilder: (context, index) {
            final activity = activities[index];
            final iconName = activity['icon'] as String? ?? '';

            return Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 27,
                    height: 27,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD5F1EC),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      iconMap[iconName] ?? Icons.explore_outlined,
                      color: AppColors.secondary,
                      size: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    activity['title'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.darkNavy,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    activity['subtitle'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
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


  // --------------------------------------------------
  // BEST SEASON
  // --------------------------------------------------


  Widget _buildBestSeason(Map<String, dynamic> destination) {
    final bestSeason =
        destination['bestSeason'] as Map<String, dynamic>? ?? {};

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.calendar_month_rounded,
            color: AppColors.secondary,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bestSeason['title'] ?? 'Best Season',
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  bestSeason['description'] ?? 'Information unavailable.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // --------------------------------------------------
  // PLAN YOUR VISIT
  // --------------------------------------------------


  Widget _buildPlanYourVisit(Map<String, dynamic> destination) {
    final plan =
        destination['planYourVisit'] as Map<String, dynamic>? ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Plan Your Visit'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            children: [
              _planItem(
                Icons.location_on_outlined,
                'LOCATION',
                plan['location'] ?? 'Not available',
              ),
              _planItem(
                Icons.directions_car_outlined,
                'GETTING THERE',
                plan['gettingThere'] ?? 'Not available',
              ),
              _planItem(
                Icons.confirmation_number_outlined,
                'ENTRY FEE',
                plan['entryFee'] ?? 'Not available',
              ),
              _planItem(
                Icons.access_time_rounded,
                'OPENING HOURS',
                plan['openingHours'] ?? 'Not available',
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Visitor information should be verified before travelling.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 9,
          ),
        ),
      ],
    );
  }


  Widget _planItem(
      IconData icon,
      String title,
      String value, {
        bool isLast = false,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.secondary,
            size: 17,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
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

  // --------------------------------------------------
  // LOCATION MAP
  // --------------------------------------------------

  Widget _buildLocationMap(Map<String, dynamic> destination) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Location',
          destination['mapArea'] ?? destination['location'] ?? '',
        ),
        const SizedBox(height: 10),
        Container(
          height: 165,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFDCEFE2),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MapPainter(),
                ),
              ),
              Center(
                child: Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 9,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
              ),
              Positioned(
                bottom: 9,
                left: 35,
                right: 35,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(25),
                    onTap: () {
                      _showMessage('Interactive map coming soon.');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            color: AppColors.secondary,
                            size: 15,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'View on Interactive Map',
                            style: TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // NEARBY PLACES
  // --------------------------------------------------


  Widget _buildNearbyPlaces(Map<String, dynamic> destination) {
    final places = (destination['nearbyPlaces'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Nearby Places'),
        const SizedBox(height: 10),
        SizedBox(
          height: 145,
          child: places.isEmpty
              ? const Center(
            child: Text('No nearby places available'),
          )
              : ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: places.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final place = places[index];

              return SizedBox(
                width: 155,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    color: _cardColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                place['imageUrl'] ?? '',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.white,
                                    child: const Icon(
                                      Icons.image_not_supported_outlined,
                                    ),
                                  );
                                },
                              ),
                              Positioned(
                                top: 7,
                                right: 7,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(
                                      alpha: 0.55,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    place['distance'] ?? 'Nearby',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place['name'] ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.darkNavy,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                place['subtitle'] ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }


  // --------------------------------------------------
  // TRAVEL TIPS
  // --------------------------------------------------


  Widget _buildTravelTips(Map<String, dynamic> destination) {
    final tips = (destination['travelTips'] as List<dynamic>? ?? [])
        .cast<String>();

    final icons = [
      Icons.water_drop_outlined,
      Icons.accessibility_new_rounded,
      Icons.camera_alt_outlined,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Travel Tips'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            children: List.generate(tips.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == tips.length - 1 ? 0 : 11,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      icons[index % icons.length],
                      color: AppColors.secondary,
                      size: 16,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        tips[index],
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }


  // --------------------------------------------------
  // BOTTOM ACTION BAR
  // --------------------------------------------------



  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF4FAFD),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: () async {
                final wasSaved = _isSaved;

                setState(() {
                  _isSaved = !_isSaved;
                });

                try {
                  if (_isSaved) {
                    await _savedPlacesService.saveDestination(
                      widget.destinationId,
                    );
                  } else {
                    await _savedPlacesService.removeDestination(
                      widget.destinationId,
                    );
                  }

                  if (!mounted) return;

                  _showMessage(
                    _isSaved
                        ? 'Destination added to saved places.'
                        : 'Destination removed from saved places.',
                  );
                } catch (error) {
                  if (!mounted) return;

                  setState(() {
                    _isSaved = wasSaved;
                  });

                  _showMessage('Unable to update saved places.');
                }
              },
              icon: Icon(
                _isSaved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 17,
              ),
              label: Text(_isSaved ? 'Saved' : 'Save'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondary,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: AppColors.secondary.withValues(alpha: 0.3),
                ),
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: ElevatedButton.icon(
              onPressed: () {
                _showMessage('Add to Trip functionality coming soon.');
              },
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text('Add to Trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }



  // --------------------------------------------------
  // REUSABLE SECTION HEADERS
  // --------------------------------------------------

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.darkNavy,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _sectionHeader(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sectionTitle(title),
        Text(
          action,
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// --------------------------------------------------
// INFORMATION CARD
// --------------------------------------------------

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F3FC),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Container(
            width: 33,
            height: 33,
            decoration: const BoxDecoration(
              color: Color(0xFFD4EFED),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.secondary,
              size: 17,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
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

// --------------------------------------------------
// DECORATIVE MAP BACKGROUND
// --------------------------------------------------

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final road1 = Path()
      ..moveTo(-10, size.height * 0.2)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.4,
        size.width * 0.6,
        size.height * 0.1,
        size.width + 10,
        size.height * 0.5,
      );

    final road2 = Path()
      ..moveTo(size.width * 0.2, -10)
      ..cubicTo(
        size.width * 0.4,
        size.height * 0.3,
        size.width * 0.2,
        size.height * 0.7,
        size.width * 0.5,
        size.height + 10,
      );

    canvas.drawPath(road1, roadPaint);
    canvas.drawPath(road2, roadPaint);

    final greenPaint = Paint()
      ..color = const Color(0xFFD1E8D8);

    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.2),
      35,
      greenPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.75),
      50,
      greenPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.15),
      28,
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
