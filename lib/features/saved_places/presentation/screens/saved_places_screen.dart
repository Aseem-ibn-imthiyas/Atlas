
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _background = Color(0xFFF7FCFC);
  static const Color _muted = Color(0xFF82949D);
  static const Color _lightBlue = Color(0xFFEAF6FD);

  final TextEditingController _searchController = TextEditingController();

  int _selectedCategory = 0;
  String _sortBy = 'Recently Saved';

  final List<String> _categories = [
    'All',
    'Nature',
    'Beaches',
    'Culture',
    'Adventure',
  ];

  final List<_SavedPlace> _places = [
    _SavedPlace(
      name: 'Nine Arch Bridge',
      category: 'Nature & Landmark',
      location: 'Ella, Sri Lanka',
      description:
      'A famous colonial stone viaduct framed by rolling emerald tea estates, mist-covered hills and lush scenery.',
      image: 'assets/images/Elle.png',
      rating: '4.9',
      reviews: '1.2k',
      saved: true,
      offline: true,
    ),
    _SavedPlace(
      name: 'Sigiriya Lion Rock Fortress',
      category: 'Historical Citadel',
      location: 'Sigiriya Rock, Sri Lanka',
      description:
      '5th-century ancient palace citadel built atop a dramatic 200-meter sheer monolithic rock.',
      image: 'assets/images/Sigiriya.png',
      rating: '4.9',
      reviews: '3.4k',
      saved: true,
      offline: true,
    ),
    _SavedPlace(
      name: 'Mirissa Palm Coconut Hill & Bay',
      category: 'Beaches & Marine',
      location: 'Mirissa, Southern Province',
      description:
      'Crescent golden beach known for peaceful offshore whale watching, coral reefs and beautiful sunsets.',
      image: 'assets/images/Galle_Fort.png',
      rating: '4.8',
      reviews: '890',
      saved: true,
      offline: true,
    ),
    _SavedPlace(
      name: 'Diyaluma Falls Natural Pools',
      category: 'Nature & Waterfalls',
      location: 'Koslanda, Badulla District',
      description:
      'Second-highest waterfall in Sri Lanka featuring thrilling multi-tier natural infinity rock pools.',
      image: 'assets/images/Diyaluma_Falls.png',
      rating: '4.9',
      reviews: '640',
      saved: true,
      offline: true,
    ),
  ];

  List<_SavedPlace> get _filteredPlaces {
    final query = _searchController.text.trim().toLowerCase();

    final results = _places.where((place) {
      final matchesSearch = query.isEmpty ||
          place.name.toLowerCase().contains(query) ||
          place.location.toLowerCase().contains(query) ||
          place.category.toLowerCase().contains(query);

      final selected = _categories[_selectedCategory];

      final matchesCategory = selected == 'All' ||
          (selected == 'Nature' &&
              (place.category.toLowerCase().contains('nature') ||
                  place.category.toLowerCase().contains('waterfall'))) ||
          (selected == 'Beaches' &&
              place.category.toLowerCase().contains('beach')) ||
          (selected == 'Culture' &&
              place.category.toLowerCase().contains('historical')) ||
          (selected == 'Adventure' &&
              (place.category.toLowerCase().contains('adventure') ||
                  place.category.toLowerCase().contains('nature')));

      return matchesSearch && matchesCategory && place.saved;
    }).toList();

    if (_sortBy == 'Alphabetical') {
      results.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'Rating') {
      results.sort(
            (a, b) => double.parse(b.rating).compareTo(double.parse(a.rating)),
      );
    }

    return results;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleBookmark(_SavedPlace place) {
    setState(() {
      place.saved = !place.saved;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          place.saved
              ? '${place.name} saved successfully'
              : '${place.name} removed from saved places',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openDetails(_SavedPlace place) {
    context.push('/destination-details');
  }

  void _addToTrip(_SavedPlace place) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${place.name} selected to add to your trip'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 25, 24, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter Saved Places',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Sort by',
                    style: TextStyle(
                      color: _navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...[
                    'Recently Saved',
                    'Alphabetical',
                    'Rating',
                  ].map((option) {
                    return RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      activeColor: _teal,
                      title: Text(
                        option,
                        style: const TextStyle(fontSize: 14),
                      ),
                      value: option,
                      groupValue: _sortBy,
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => _sortBy = value);
                          setState(() => _sortBy = value);
                          Navigator.pop(context);
                        }
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = _filteredPlaces;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(35, 32, 35, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 29),
                  _buildSearchBar(),
                  const SizedBox(height: 39),
                  _buildCategories(),
                  const SizedBox(height: 32),
                  _buildSortRow(places.length),
                  const SizedBox(height: 18),
                ]),
              ),
            ),
            if (places.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 48,
                        color: _muted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No saved places found',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Try another search or category.',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(35, 0, 35, 25),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPlaceCard(places[index]),
                      );
                    },
                    childCount: places.length,
                  ),
                ),
              ),
          ],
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
                color: _navy,
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Saved Place',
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
          'Saved extraordinary Destination',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }


  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: Color(0xFF777777),
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search Place',
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      filled: false,
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: _muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: _teal,
          shape: const CircleBorder(),
          elevation: 3,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _showFilterOptions,
            child: const SizedBox(
              width: 51,
              height: 51,
              child: Icon(
                Icons.tune,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    final icons = [
      Icons.grid_view_rounded,
      Icons.forest_outlined,
      Icons.beach_access_outlined,
      Icons.account_balance_outlined,
      Icons.hiking_outlined,
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final selected = _selectedCategory == index;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: selected ? _teal : Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: selected
                    ? []
                    : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.025),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icons[index],
                    size: 16,
                    color: selected ? Colors.white : _teal,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _categories[index],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF444444),
                      fontSize: 13,
                      fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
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

  Widget _buildSortRow(int count) {
    return Row(
      children: [
        const Text(
          'Sort:',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 12,
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: _showFilterOptions,
          child: Row(
            children: [
              Text(
                _sortBy,
                style: const TextStyle(
                  color: Color(0xFF086B8A),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF086B8A),
                size: 17,
              ),
            ],
          ),
        ),
        const Spacer(),
        Text(
          '$count loaded in offline view',
          style: const TextStyle(
            color: Color(0xFF555555),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceCard(_SavedPlace place) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlaceImage(place),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  place.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF555555),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _openDetails(place),
                        child: const Row(
                          children: [
                            Text(
                              'View Details',
                              style: TextStyle(
                                color: Color(0xFF086B8A),
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward,
                              color: Color(0xFF086B8A),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: () => _addToTrip(place),
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text(
                          'Add to Trip',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: _teal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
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

  Widget _buildPlaceImage(_SavedPlace place) {
    return SizedBox(
      height: 208,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(19),
            ),
            child: Image.asset(
              place.image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: _lightBlue,
                child: const Icon(
                  Icons.image_outlined,
                  size: 45,
                  color: _teal,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.22),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.93),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                place.category,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Positioned(
            top: 11,
            right: 11,
            child: Material(
              color: Colors.white.withValues(alpha: 0.96),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _toggleBookmark(place),
                child: SizedBox(
                  width: 41,
                  height: 41,
                  child: Icon(
                    place.saved
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: _teal,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: _turquoise,
                  size: 17,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    place.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.star,
                  color: Color(0xFFFFD43B),
                  size: 16,
                ),
                const SizedBox(width: 3),
                Text(
                  place.rating,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${place.reviews})',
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
    );
  }
}

class _SavedPlace {
  final String name;
  final String category;
  final String location;
  final String description;
  final String image;
  final String rating;
  final String reviews;
  final bool offline;
  bool saved;

  _SavedPlace({
    required this.name,
    required this.category,
    required this.location,
    required this.description,
    required this.image,
    required this.rating,
    required this.reviews,
    required this.saved,
    required this.offline,
  });
}
