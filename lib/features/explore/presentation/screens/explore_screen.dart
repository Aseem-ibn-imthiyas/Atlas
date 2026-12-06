
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:atlas/app/theme/app_colors.dart';
import 'package:atlas/shared/widgets/animated_navigation_bar.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExploreHeader(),
              SizedBox(height: 20),
              DestinationSearch(),
              SizedBox(height: 18),
              CategoryFilters(),
              SizedBox(height: 24),
              FeaturedDestination(),
              SizedBox(height: 24),
              PopularDestinations(),
              SizedBox(height: 24),
              ExploreInterests(),
              SizedBox(height: 24),
              AllDestinations(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AnimatedNavigationBar(
        selectedIndex: 1,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore',
          style: TextStyle(
            color: AppColors.darkNavy,
            fontSize: 27,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Discover extraordinary Destination',
          style: TextStyle(
            color: AppColors.textSecondary,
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
  const DestinationSearch({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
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
              decoration: InputDecoration(
                hintText: 'Search destinations',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.grey.shade600,
                  size: 21,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.20),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Destination filters coming soon.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// CATEGORY FILTERS
// ============================================================

class CategoryFilters extends StatefulWidget {
  const CategoryFilters({super.key});

  @override
  State<CategoryFilters> createState() => _CategoryFiltersState();
}

class _CategoryFiltersState extends State<CategoryFilters> {
  int _selectedIndex = 0;

  static const List<_CategoryItem> _categories = [
    _CategoryItem(label: 'All', icon: Icons.apps_rounded),
    _CategoryItem(label: 'Nature', icon: Icons.park_outlined),
    _CategoryItem(label: 'Beaches', icon: Icons.beach_access_outlined),
    _CategoryItem(label: 'Culture', icon: Icons.temple_buddhist_outlined),
    _CategoryItem(label: 'Heritage', icon: Icons.account_balance_outlined),
    _CategoryItem(label: 'Wildlife', icon: Icons.pets_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) =>
        const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
            },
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
                    : Colors.white,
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
                    category.label,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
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
  final String label;
  final IconData icon;

  const _CategoryItem({
    required this.label,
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
                Image.asset(
                  'assets/images/Elle.png',
                  fit: BoxFit.cover,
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
                      _badge('FEATURED', Colors.teal.shade800),
                      const SizedBox(width: 6),
                      _badge(
                        '✓ Offline Ready',
                        const Color(0xFF173B4A)
                            .withValues(alpha: 0.75),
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
                          const Expanded(
                            child: Text(
                              'Badulla District · Central Highlands',
                              style: TextStyle(
                                color: Color(0xFF7DE1D5),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          _rating(),
                        ],
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Ella Sanctuary',
                        style: TextStyle(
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
                  'Experience ethereal misty peaks, sweeping green tea plantations, and the world-famous scenic railway.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    _tag('Scenic Rail'),
                    const SizedBox(width: 7),
                    _tag('Waterfalls'),
                    const Spacer(),
                    SizedBox(
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Ella destination guide coming soon.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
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
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Explore Guide',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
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

  Widget _rating() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            color: Color(0xFF7DE1D5),
            size: 15,
          ),
          SizedBox(width: 3),
          Text(
            '4.9 (1.2k)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF426779),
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
  const PopularDestinations({super.key});

  static const List<Map<String, String>> destinations = [
    {
      'name': 'Sigiriya Rock',
      'location': 'Matale, Sri Lanka',
      'image': 'assets/images/Sigiriya.png',
      'rating': '4.9',
    },
    {
      'name': 'Unawatuna Beach',
      'location': 'Galle, Sri Lanka',
      'image': 'assets/images/Unawattuna.png',
      'rating': '4.8',
    },
    {
      'name': 'Galle Fort',
      'location': 'Galle, Sri Lanka',
      'image': 'assets/images/Galle_Fort.png',
      'rating': '4.8',
    },
    {
      'name': 'Nuwara Eliya',
      'location': 'Central Province, Sri Lanka',
      'image': 'assets/images/Nuwareliya.png',
      'rating': '4.9',
    },
    {
      'name': 'Horton Plains',
      'location': 'Nuwara Eliya, Sri Lanka',
      'image': 'assets/images/Horton_Plains.png',
      'rating': '4.9',
    },
    {
      'name': 'Yala National Park',
      'location': 'Southern Province, Sri Lanka',
      'image': 'assets/images/Yala_National_Park.png',
      'rating': '4.8',
    },
    {
      'name': 'Diyaluma Falls',
      'location': 'Badulla, Sri Lanka',
      'image': 'assets/images/Diyaluma_Falls.png',
      'rating': '4.9',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Popular Destinations',
                style: TextStyle(
                  color: AppColors.darkNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All destinations coming soon.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Text(
                'See All',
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
        SizedBox(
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
        context.go('/destination-details');
      },
      child: Container(
        width: 165,
        decoration: BoxDecoration(
          color: Colors.white,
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
                  Image.asset(
                    destination['image']!,
                    fit: BoxFit.cover,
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
                      color: AppColors.darkNavy,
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
                            color: AppColors.textSecondary,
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
                          color: AppColors.darkNavy,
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
      'name': 'Nature',
      'image': 'assets/images/Horton_Plains.png',
      'count': 'Explore nature',
    },
    {
      'name': 'Beaches',
      'image': 'assets/images/Unawattuna.png',
      'count': 'Explore beaches',
    },
    {
      'name': 'Culture',
      'image': 'assets/images/Dalada_Maligawa.png',
      'count': 'Explore culture',
    },
    {
      'name': 'Adventure',
      'image': 'assets/images/Diyaluma_Falls.png',
      'count': 'Explore adventure',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore by Interest',
          style: TextStyle(
            color: AppColors.darkNavy,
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
            return _InterestCard(interest: interest);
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${interest['name']} destinations coming soon.',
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
                    interest['name']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    interest['count']!,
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
  const AllDestinations({super.key});

  @override
  State<AllDestinations> createState() => _AllDestinationsState();
}

class _AllDestinationsState extends State<AllDestinations> {
  bool _isGridView = true;
  String _sortBy = 'Popular';

  static const List<Map<String, String>> destinations = [
    {
      'name': 'Temple of the Tooth',
      'location': 'Kandy, Sri Lanka',
      'image': 'assets/images/Dalada_Maligawa.png',
      'category': 'Culture',
      'rating': '4.9',
    },
    {
      'name': 'Ella',
      'location': 'Badulla, Sri Lanka',
      'image': 'assets/images/Elle.png',
      'category': 'Nature',
      'rating': '4.9',
    },
    {
      'name': 'Galle Fort',
      'location': 'Galle, Sri Lanka',
      'image': 'assets/images/Galle_Fort.png',
      'category': 'Heritage',
      'rating': '4.8',
    },
    {
      'name': 'Horton Plains',
      'location': 'Nuwara Eliya, Sri Lanka',
      'image': 'assets/images/Horton_Plains.png',
      'category': 'Nature',
      'rating': '4.9',
    },
    {
      'name': 'Nuwara Eliya',
      'location': 'Central Province, Sri Lanka',
      'image': 'assets/images/Nuwareliya.png',
      'category': 'Nature',
      'rating': '4.8',
    },
    {
      'name': 'Sigiriya',
      'location': 'Matale, Sri Lanka',
      'image': 'assets/images/Sigiriya.png',
      'category': 'Heritage',
      'rating': '4.9',
    },
    {
      'name': 'Unawatuna',
      'location': 'Galle, Sri Lanka',
      'image': 'assets/images/Unawattuna.png',
      'category': 'Beach',
      'rating': '4.8',
    },
    {
      'name': 'Yala National Park',
      'location': 'Southern Province, Sri Lanka',
      'image': 'assets/images/Yala_National_Park.png',
      'category': 'Wildlife',
      'rating': '4.8',
    },
    {
      'name': 'Diyaluma Falls',
      'location': 'Badulla, Sri Lanka',
      'image': 'assets/images/Diyaluma_Falls.png',
      'category': 'Adventure',
      'rating': '4.9',
    },
  ];

  List<Map<String, String>> get _sortedDestinations {
    final result = List<Map<String, String>>.from(destinations);

    if (_sortBy == 'Name') {
      result.sort(
            (a, b) => a['name']!.compareTo(b['name']!),
      );
    } else if (_sortBy == 'Rating') {
      result.sort(
            (a, b) => b['rating']!.compareTo(a['rating']!),
      );
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'All Destinations',
                style: TextStyle(
                  color: AppColors.darkNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _viewButton(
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
              'Sort by:',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 5),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _sortBy,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.secondary,
                ),
                style: TextStyle(
                  color: AppColors.darkNavy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Popular',
                    child: Text('Popular'),
                  ),
                  DropdownMenuItem(
                    value: 'Name',
                    child: Text('Name'),
                  ),
                  DropdownMenuItem(
                    value: 'Rating',
                    child: Text('Rating'),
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
              '${_sortedDestinations.length} destinations',
              style: TextStyle(
                color: AppColors.textSecondary,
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
            itemCount: _sortedDestinations.length,
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 205,
            ),
            itemBuilder: (context, index) {
              return _DestinationCard(
                destination: _sortedDestinations[index],
              );
            },
          )
        else
          Column(
            children: _sortedDestinations.map((destination) {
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
  }

  Widget _viewButton({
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
              : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected
                ? AppColors.secondary
                : AppColors.border,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: selected
              ? Colors.white
              : AppColors.textSecondary,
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
        _showMessage(context, destination['name']!);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
                  Image.asset(
                    destination['image']!,
                    fit: BoxFit.cover,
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
                      color: AppColors.darkNavy,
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
                      color: AppColors.textSecondary,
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
                          color: AppColors.darkNavy,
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
        _showMessage(context, destination['name']!);
      },
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset(
                destination['image']!,
                width: 95,
                height: double.infinity,
                fit: BoxFit.cover,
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
                      color: AppColors.darkNavy,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    destination['location']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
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
                          color: AppColors.darkNavy,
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

// ============================================================
// SHARED MESSAGE HELPER
// ============================================================

void _showMessage(BuildContext context, String name) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$name destination guide coming soon.'),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
