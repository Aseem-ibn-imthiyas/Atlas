
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:atlas/app/theme/app_colors.dart';
import 'package:atlas/app/theme/theme_provider.dart';
import 'package:atlas/core/services/destination_service.dart';
import 'package:atlas/l10n/app_localizations.dart';
import 'package:atlas/shared/widgets/animated_navigation_bar.dart';
import 'package:atlas/shared/widgets/connection_status_badge.dart';

// ============================================================
// EXPLORE THEME HELPERS
// ============================================================

bool _isDarkMode(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

Color _exploreSurface(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFF1B2A32)
      : Colors.white;
}

Color _explorePrimaryText(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFFF1F5F6)
      : AppColors.darkNavy;
}

Color _exploreSecondaryText(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFFB0BEC5)
      : AppColors.textSecondary;
}

Color _exploreBorder(BuildContext context) {
  return _isDarkMode(context)
      ? const Color(0xFF344750)
      : AppColors.border;
}

// ============================================================
// EXPLORE SCREEN
// ============================================================


class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);

    final background = isDark
        ? const Color(0xFF101C22)
        : const Color(0xFFF7FCFC);

    final hasActiveSearch = _searchQuery.isNotEmpty;
    final hasActiveCategory = _selectedCategory != 'All';

    final showFilteredResults =
        hasActiveSearch || hasActiveCategory;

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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExploreHeader(),
                  const SizedBox(height: 16),
                  const SizedBox(
                    width: double.infinity,
                    child: ConnectionStatusBadge(),
                  ),
                  const SizedBox(height: 16),

                  DestinationSearch(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                  ),

                  const SizedBox(height: 18),

                  CategoryFilters(
                    selectedCategory: _selectedCategory,
                    onCategoryChanged: _onCategoryChanged,
                  ),

                  const SizedBox(height: 24),

                  if (showFilteredResults)
                    AllDestinations(
                      searchQuery: _searchQuery,
                      selectedCategory: _selectedCategory,
                    )
                  else ...[
                    const FeaturedDestination(),
                    const SizedBox(height: 24),
                    PopularDestinations(),
                    const SizedBox(height: 24),
                    const ExploreInterests(),
                    const SizedBox(height: 24),
                    const AllDestinations(),
                  ],
                ],
              ),
            ),
          ),
          bottomNavigationBar: const AnimatedNavigationBar(
            selectedIndex: 1,
          ),
        ),
      ),
    );
  }
}


// ============================================================
// EXPLORE HEADER
// ============================================================

class ExploreHeader extends StatelessWidget {
  const ExploreHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.explore,
          style: TextStyle(
            color: _explorePrimaryText(context),
            fontSize: 27,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          l10n.exploreSubtitle,
          style: TextStyle(
            color: _exploreSecondaryText(context),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
// ============================================================
// DESTINATION SEARCH
// ============================================================


class DestinationSearch extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const DestinationSearch({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 52,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _exploreSurface(context),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          color: _explorePrimaryText(context),
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: l10n.searchDestinations,
          hintStyle: TextStyle(
            color: _exploreSecondaryText(context),
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: _isDarkMode(context)
                ? const Color(0xFFB0BEC5)
                : Colors.grey.shade600,
            size: 21,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
            onPressed: () {
              controller.clear();
              onChanged('');
            },
            icon: Icon(
              Icons.close_rounded,
              color: _exploreSecondaryText(context),
              size: 19,
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
          ),
        ),
      ),
    );
  }
}


// ============================================================
// CATEGORY FILTERS
// ============================================================


class CategoryFilters extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  const CategoryFilters({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  static const List<_CategoryItem> _categories = [
    _CategoryItem(labelKey: 'all', value: 'All', icon: Icons.apps_rounded),
    _CategoryItem(labelKey: 'nature', value: 'Nature', icon: Icons.park_outlined),
    _CategoryItem(labelKey: 'beach', value: 'Beach', icon: Icons.beach_access_outlined),
    _CategoryItem(labelKey: 'culture', value: 'Culture', icon: Icons.temple_buddhist_outlined),
    _CategoryItem(labelKey: 'heritage', value: 'Heritage', icon: Icons.account_balance_outlined),
    _CategoryItem(labelKey: 'wildlife', value: 'Wildlife', icon: Icons.pets_outlined),
    _CategoryItem(labelKey: 'adventure', value: 'Adventure', icon: Icons.hiking_rounded),
  ];

  String _getCategoryLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'all':
        return l10n.all;
      case 'nature':
        return l10n.nature;
      case 'beach':
        return l10n.beaches;
      case 'culture':
        return l10n.culture;
      case 'heritage':
        return l10n.heritage;
      case 'wildlife':
        return l10n.wildlife;
      case 'adventure':
        return l10n.adventure;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) =>
        const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = selectedCategory == category.value;

          return GestureDetector(
            onTap: () => onCategoryChanged(category.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.secondary
                    : _exploreSurface(context),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    category.icon,
                    size: 15,
                    color: isSelected
                        ? Colors.white
                        : AppColors.secondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _getCategoryLabel(l10n, category.labelKey),
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : _exploreSecondaryText(context),
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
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
}

class _CategoryItem {
  final String labelKey;
  final String value;
  final IconData icon;

  const _CategoryItem({
    required this.labelKey,
    required this.value,
    required this.icon,
  });
}


// ============================================================
// FEATURED DESTINATION
// ============================================================

class FeaturedDestination extends StatefulWidget {
  const FeaturedDestination({super.key});

  @override
  State<FeaturedDestination> createState() =>
      _FeaturedDestinationState();
}

class _FeaturedDestinationState extends State<FeaturedDestination> {
  bool _isFavourite = false;

  final DestinationService _destinationService =
  DestinationService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _destinationService.getDestinations(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            l10n.featuredDestinationError,
            style: TextStyle(
              color: _exploreSecondaryText(context),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 210,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final featuredDestinations = (snapshot.data ?? [])
            .where(
              (destination) => destination['isFeatured'] == true,
        )
            .toList();

        if (featuredDestinations.isEmpty) {
          return const SizedBox.shrink();
        }

        final destination = featuredDestinations.first;

        return Container(
          decoration: BoxDecoration(
            color: _exploreSurface(context),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkNavy.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 210,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      destination['imageUrl']?.toString() ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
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
                            Colors.black.withValues(alpha: 0.10),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.75),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 12,
                      child: Row(
                        children: [
                          _badge(
                            l10n.featured,
                            Colors.teal.shade800,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: () {
                            setState(() {
                              _isFavourite = !_isFavourite;
                            });
                          },
                          icon: Icon(
                            _isFavourite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: _isFavourite
                                ? Colors.red
                                : AppColors.darkNavy,
                            size: 21,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 13,
                      right: 13,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: Color(0xFF7DE1D5),
                                size: 15,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  destination['location']
                                      ?.toString() ??
                                      '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF7DE1D5),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              _rating(
                                destination['rating']?.toString() ??
                                    '0',
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            destination['name']?.toString() ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.featuredDestinationDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _exploreSecondaryText(context),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        _tag(context, l10n.scenicRail),
                        const SizedBox(width: 7),
                        _tag(context, l10n.waterfalls),
                        const Spacer(),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () {
                              context.go(
                                '/destination-details/${destination['id']}',
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.darkNavy,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.exploreGuide,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                ),
                              ],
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
        );
      },
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _rating(String rating) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            color: Color(0xFF7DE1D5),
            size: 15,
          ),
          const SizedBox(width: 3),
          Text(
            rating,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: _isDarkMode(context)
            ? const Color(0xFF29434C)
            : const Color(0xFFE8F4FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _isDarkMode(context)
              ? const Color(0xFFDCE7EA)
              : const Color(0xFF426779),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ============================================================
// POPULAR DESTINATIONS
// ============================================================

class PopularDestinations extends StatelessWidget {
  PopularDestinations({super.key});

  final DestinationService _destinationService =
  DestinationService();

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
                l10n.popularDestinations,
                style: TextStyle(
                  color: _explorePrimaryText(context),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.allDestinationsComingSoon),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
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
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _destinationService.getDestinations(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                l10n.popularDestinationsError,
                style: TextStyle(
                  color: _exploreSecondaryText(context),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 205,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final destinations = (snapshot.data ?? [])
                .where(
                  (destination) =>
              destination['isPopular'] == true,
            )
                .map(
                  (destination) => <String, String>{
                'id': destination['id'].toString(),
                'name': destination['name']?.toString() ?? '',
                'location':
                destination['location']?.toString() ?? '',
                'image':
                destination['imageUrl']?.toString() ?? '',
                'rating':
                destination['rating']?.toString() ?? '0',
              },
            )
                .toList();

            if (destinations.isEmpty) {
              return Text(
                l10n.noPopularDestinations,
                style: TextStyle(
                  color: _exploreSecondaryText(context),
                ),
              );
            }

            return SizedBox(
              height: 205,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 8),
                itemCount: destinations.length,
                separatorBuilder: (context, index) =>
                const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return _PopularDestinationCard(
                    destination: destinations[index],
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PopularDestinationCard extends StatefulWidget {
  final Map<String, String> destination;

  const _PopularDestinationCard({
    required this.destination,
  });

  @override
  State<_PopularDestinationCard> createState() =>
      _PopularDestinationCardState();
}

class _PopularDestinationCardState
    extends State<_PopularDestinationCard> {
  bool _isFavourite = false;

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;

    return GestureDetector(
      onTap: () {
        context.go('/destination-details/${destination['id']}');
      },
      child: Container(
        width: 165,
        decoration: BoxDecoration(
          color: _exploreSurface(context),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkNavy.withValues(alpha: 0.06),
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
              height: 112,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    destination['image'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.95),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() {
                            _isFavourite = !_isFavourite;
                          });
                        },
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            _isFavourite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 17,
                            color: _isFavourite
                                ? Colors.red
                                : AppColors.darkNavy,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination['name']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _explorePrimaryText(context),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: AppColors.secondary,
                        size: 12,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          destination['location']!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _exploreSecondaryText(context),
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB547),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        destination['rating']!,
                        style: TextStyle(
                          color: _explorePrimaryText(context),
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
    );
  }
}

// ============================================================
// EXPLORE BY INTEREST
// ============================================================

class ExploreInterests extends StatelessWidget {
  const ExploreInterests({super.key});

  static const List<Map<String, String>> interests = [
    {
      'nameKey': 'nature',
      'image': 'assets/images/Horton_Plains.png',
      'countKey': 'exploreNature',
    },
    {
      'nameKey': 'beach',
      'image': 'assets/images/Unawattuna.png',
      'countKey': 'exploreBeaches',
    },
    {
      'nameKey': 'culture',
      'image': 'assets/images/Dalada_Maligawa.png',
      'countKey': 'exploreCulture',
    },
    {
      'nameKey': 'adventure',
      'image': 'assets/images/Diyaluma_Falls.png',
      'countKey': 'exploreAdventure',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.exploreInterests,
          style: TextStyle(
            color: _explorePrimaryText(context),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: interests.length,
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 145,
          ),
          itemBuilder: (context, index) {
            final interest = interests[index];

            return _InterestCard(
              interest: interest,
            );
          },
        ),
      ],
    );
  }
}

class _InterestCard extends StatelessWidget {
  final Map<String, String> interest;

  const _InterestCard({
    required this.interest,
  });

  String _getInterestName(AppLocalizations l10n, String key) {
    switch (key) {
      case 'nature':
        return l10n.nature;
      case 'beach':
        return l10n.beaches;
      case 'culture':
        return l10n.culture;
      case 'adventure':
        return l10n.adventure;
      default:
        return key;
    }
  }

  String _getInterestCount(AppLocalizations l10n, String key) {
    switch (key) {
      case 'exploreNature':
        return l10n.exploreNature;
      case 'exploreBeaches':
        return l10n.exploreBeaches;
      case 'exploreCulture':
        return l10n.exploreCulture;
      case 'exploreAdventure':
        return l10n.exploreAdventure;
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final name = _getInterestName(
      l10n,
      interest['nameKey']!,
    );

    final count = _getInterestCount(
      l10n,
      interest['countKey']!,
    );

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.interestComingSoon(name),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkNavy.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              interest['image']!,
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 13,
              right: 10,
              bottom: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    count,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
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
}

// ============================================================
// ALL DESTINATIONS
// ============================================================


class AllDestinations extends StatefulWidget {
  final String searchQuery;
  final String selectedCategory;

  const AllDestinations({
    super.key,
    this.searchQuery = '',
    this.selectedCategory = 'All',
  });

  @override
  State<AllDestinations> createState() => _AllDestinationsState();
}

class _AllDestinationsState extends State<AllDestinations> {
  bool _isGridView = true;
  String _sortBy = 'Popular';

  final DestinationService _destinationService =
  DestinationService();

  List<Map<String, String>> _prepareDestinations(
      List<Map<String, dynamic>> documents,
      ) {
    var result = documents.map((destination) {
      return <String, String>{
        'id': destination['id']?.toString() ?? '',
        'name': destination['name']?.toString() ?? '',
        'location': destination['location']?.toString() ?? '',
        'image': destination['imageUrl']?.toString() ?? '',
        'category': destination['category']?.toString() ?? '',
        'rating': destination['rating']?.toString() ?? '0',
        'isPopular':
        destination['isPopular'] == true ? 'true' : 'false',
      };
    }).toList();

    // Filter by selected category.
    if (widget.selectedCategory != 'All') {
      result = result.where((destination) {
        return destination['category']?.trim().toLowerCase() ==
            widget.selectedCategory.trim().toLowerCase();
      }).toList();
    }

    // Search by destination name or location.
    if (widget.searchQuery.isNotEmpty) {
      result = result.where((destination) {
        final name = destination['name']!.toLowerCase();
        final location = destination['location']!.toLowerCase();

        return name.contains(widget.searchQuery) ||
            location.contains(widget.searchQuery);
      }).toList();
    }

    // Sorting.
    if (_sortBy == 'Name') {
      result.sort(
            (a, b) => a['name']!.compareTo(b['name']!),
      );
    } else if (_sortBy == 'Rating') {
      result.sort(
            (a, b) =>
            (double.tryParse(b['rating']!) ?? 0)
                .compareTo(double.tryParse(a['rating']!) ?? 0),
      );
    } else {
      result.sort((a, b) {
        final aPopular = a['isPopular'] == 'true';
        final bPopular = b['isPopular'] == 'true';

        return (bPopular ? 1 : 0).compareTo(aPopular ? 1 : 0);
      });
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final isSearching = widget.searchQuery.isNotEmpty;
    final isFiltering = widget.selectedCategory != 'All';

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _destinationService.getDestinations(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l10n.destinationsError,
                style: TextStyle(
                  color: _exploreSecondaryText(context),
                ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final destinations = _prepareDestinations(
          snapshot.data ?? [],
        );

        if (destinations.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 38,
                    color: _exploreSecondaryText(context),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isSearching
                        ? 'No destinations found for "${widget.searchQuery}"'
                        : isFiltering
                        ? 'No destinations found in ${widget.selectedCategory}'
                        : l10n.noDestinations,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _exploreSecondaryText(context),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isSearching
                        ? 'Search Results'
                        : isFiltering
                        ? '${widget.selectedCategory} Destinations'
                        : l10n.allDestinations,
                    style: TextStyle(
                      color: _explorePrimaryText(context),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _viewButton(
                  context: context,
                  icon: Icons.grid_view_rounded,
                  selected: _isGridView,
                  onTap: () {
                    setState(() {
                      _isGridView = true;
                    });
                  },
                ),
                const SizedBox(width: 5),
                _viewButton(
                  context: context,
                  icon: Icons.view_list_rounded,
                  selected: !_isGridView,
                  onTap: () {
                    setState(() {
                      _isGridView = false;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.sort_rounded,
                  color: AppColors.secondary,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Text(
                  l10n.sortBy,
                  style: TextStyle(
                    color: _exploreSecondaryText(context),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 5),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sortBy,
                    dropdownColor: _exploreSurface(context),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.secondary,
                    ),
                    style: TextStyle(
                      color: _explorePrimaryText(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'Popular',
                        child: Text(l10n.popular),
                      ),
                      DropdownMenuItem(
                        value: 'Name',
                        child: Text(l10n.name),
                      ),
                      DropdownMenuItem(
                        value: 'Rating',
                        child: Text(l10n.rating),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _sortBy = value;
                        });
                      }
                    },
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.destinationsCount(
                    destinations.length.toString(),
                  ),
                  style: TextStyle(
                    color: _exploreSecondaryText(context),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isGridView)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: destinations.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 205,
                ),
                itemBuilder: (context, index) {
                  return _DestinationCard(
                    destination: destinations[index],
                  );
                },
              )
            else
              Column(
                children: destinations.map((destination) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DestinationListCard(
                      destination: destination,
                    ),
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _viewButton({
    required BuildContext context,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.secondary
              : _exploreSurface(context),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected
                ? AppColors.secondary
                : _exploreBorder(context),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: selected
              ? Colors.white
              : _exploreSecondaryText(context),
        ),
      ),
    );
  }
}


// ============================================================
// ALL DESTINATIONS - GRID CARD
// ============================================================

class _DestinationCard extends StatefulWidget {
  final Map<String, String> destination;

  const _DestinationCard({
    required this.destination,
  });

  @override
  State<_DestinationCard> createState() =>
      _DestinationCardState();
}

class _DestinationCardState extends State<_DestinationCard> {
  bool _isFavourite = false;

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;

    return GestureDetector(
      onTap: () {
        context.go('/destination-details/${destination['id']}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: _exploreSurface(context),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkNavy.withValues(alpha: 0.05),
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
              height: 112,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    destination['image'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: _favouriteButton(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination['name']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _explorePrimaryText(context),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    destination['location']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _exploreSecondaryText(context),
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB547),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        destination['rating']!,
                        style: TextStyle(
                          color: _explorePrimaryText(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        destination['category']!,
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
    );
  }

  Widget _favouriteButton() {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          setState(() {
            _isFavourite = !_isFavourite;
          });
        },
        child: SizedBox(
          width: 29,
          height: 29,
          child: Icon(
            _isFavourite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 16,
            color: _isFavourite
                ? Colors.red
                : AppColors.darkNavy,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ALL DESTINATIONS - LIST CARD
// ============================================================

class _DestinationListCard extends StatelessWidget {
  final Map<String, String> destination;

  const _DestinationListCard({
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.go('/destination-details/${destination['id']}');
      },
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: _exploreSurface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _exploreBorder(context),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.network(
                destination['image']!,
                width: 95,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination['name']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _explorePrimaryText(context),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    destination['location']?.toString() ?? '',
                    style: const TextStyle(
                      color: Color(0xFF7DE1D5),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB547),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        destination['rating']!,
                        style: TextStyle(
                          color: _explorePrimaryText(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.secondary,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}
