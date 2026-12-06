
import 'package:flutter/material.dart';
import '../../../../shared/widgets/animated_navigation_bar.dart';
import '../../../../app/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
              HomeHeader(),
              SizedBox(height: 24),
              NextAdventureCard(),
              SizedBox(height: 24),
              QuickActions(),
              SizedBox(height: 24),
              DestinationSection(),
              SizedBox(height: 24),
              SavedPlacesSection(),
              SizedBox(height: 24),
              TravelOverview(),
              SizedBox(height: 24),
              TravelMemories(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AnimatedNavigationBar(
        selectedIndex: 0,
      ),
    );
  }
}

// HOME HEADER

// HOME HEADER

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'ATLAS.',
              style: TextStyle(
                color: AppColors.darkNavy,
                fontSize: 25,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F8EF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.circle,
                    color: Color(0xFF41AE7E),
                    size: 8,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Online',
                    style: TextStyle(
                      color: Color(0xFF287B52),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  context.push('/notifications');
                },
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.darkNavy,
                  size: 21,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Hello, Traveller! 👋',
          style: TextStyle(
            color: AppColors.darkNavy,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Ready for your next adventure?',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

// NEXT ADVENTURE CARD

class NextAdventureCard extends StatelessWidget {
  const NextAdventureCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/Nuwareliya.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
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
                    child: const Text(
                      'UPCOMING TRIP',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Nuwara Eliya, Sri Lanka',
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
                        Icons.calendar_today_outlined,
                        color: Colors.white,
                        size: 12,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Your next adventure awaits',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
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
                          label: 'View Trip',
                          message: 'Trip details coming soon.',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _tripButton(
                          context,
                          label: 'Itinerary',
                          message: 'Trip itinerary coming soon.',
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

  Widget _tripButton(
      BuildContext context, {
        required String label,
        required String message,
      }) {
    return SizedBox(
      height: 34,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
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

// QUICK ACTIONS

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            color: AppColors.darkNavy,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 13),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
          children: [
            _actionCard(
              context,
              icon: Icons.add_location_alt_outlined,
              title: 'Plan a Trip',
            ),
            _actionCard(
              context,
              icon: Icons.explore_outlined,
              title: 'Explore Places',
            ),
            _actionCard(
              context,
              icon: Icons.bookmark_border_rounded,
              title: 'Saved Places',
            ),
            _actionCard(
              context,
              icon: Icons.menu_book_outlined,
              title: 'Travel Journal',
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionCard(
      BuildContext context, {
        required IconData icon,
        required String title,
      }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title screen coming soon.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: AppColors.secondary,
                size: 23,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// DESTINATION SECTION

class DestinationSection extends StatelessWidget {
  const DestinationSection({super.key});

  static const List<Map<String, String>> destinations = [
    {
      'name': 'Ella, Sri Lanka',
      'image': 'assets/images/Elle.png',
      'category': 'NATURE',
      'description': 'Cloud forests & tea ridges',
      'rating': '4.9',
    },
    {
      'name': 'Unawatuna, Sri Lanka',
      'image': 'assets/images/Unawattuna.png',
      'category': 'BEACH',
      'description': 'Golden sands & coastal beauty',
      'rating': '4.8',
    },
    {
      'name': 'Temple of the Tooth',
      'image': 'assets/images/Dalada_Maligawa.png',
      'category': 'CULTURE',
      'description': 'Sacred heritage & traditions',
      'rating': '4.9',
    },
    {
      'name': 'Sigiriya, Sri Lanka',
      'image': 'assets/images/Sigiriya.png',
      'category': 'HERITAGE',
      'description': 'Ancient wonders & history',
      'rating': '4.9',
    },
    {
      'name': 'Galle Fort, Sri Lanka',
      'image': 'assets/images/Galle_Fort.png',
      'category': 'HISTORY',
      'description': 'Colonial charm & ocean views',
      'rating': '4.8',
    },
    {
      'name': 'Horton Plains, Sri Lanka',
      'image': 'assets/images/Horton_Plains.png',
      'category': 'NATURE',
      'description': 'Misty mountains & green trails',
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
                'Explore Destinations',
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
                    content: Text('Explore screen coming soon.'),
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
        const SizedBox(height: 8),
        SizedBox(
          height: 292,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 10),
            itemCount: destinations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return _destinationCard(
                context,
                destinations[index],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _destinationCard(
      BuildContext context,
      Map<String, String> destination,
      ) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${destination['name']} details coming soon.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        width: 300,
        height: 280,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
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
                  Image.asset(
                    destination['image']!,
                    fit: BoxFit.cover,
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
                        destination['category']!,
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
                    child: _FavouriteButton(),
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
                            destination['name']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.darkNavy,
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
                          destination['rating']!,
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
                      destination['description']!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade700,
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

// SAVED PLACES SECTION

class SavedPlacesSection extends StatelessWidget {
  const SavedPlacesSection({super.key});

  static const List<Map<String, String>> savedPlaces = [
    {
      'name': 'Sigiriya',
      'location': 'Dambulla, Sri Lanka',
      'image': 'assets/images/Sigiriya.png',
    },
    {
      'name': 'Galle Fort',
      'location': 'Galle, Sri Lanka',
      'image': 'assets/images/Galle_Fort.png',
    },
    {
      'name': 'Horton Plains',
      'location': 'Nuwara Eliya, Sri Lanka',
      'image': 'assets/images/Horton_Plains.png',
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
                'Your Saved Places',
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
                    content: Text('Saved Places screen coming soon.'),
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
          height: 265,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: savedPlaces.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return _savedPlaceCard(savedPlaces[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _savedPlaceCard(Map<String, String> place) {
    return Container(
      width: 270,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    place['image']!,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _FavouriteButton(initialValue: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            place['name']!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.darkNavy,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            place['location']!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

// FAVOURITE BUTTON

class _FavouriteButton extends StatefulWidget {
  final bool initialValue;

  const _FavouriteButton({
    this.initialValue = false,
  });

  @override
  State<_FavouriteButton> createState() => _FavouriteButtonState();
}

class _FavouriteButtonState extends State<_FavouriteButton> {
  late bool isFavourite;

  @override
  void initState() {
    super.initState();
    isFavourite = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          setState(() {
            isFavourite = !isFavourite;
          });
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
                : const Color(0xFF173B4A),
            size: 23,
          ),
        ),
      ),
    );
  }
}

// TRAVEL OVERVIEW

class TravelOverview extends StatelessWidget {
  const TravelOverview({super.key});

  static const List<Map<String, dynamic>> statistics = [
    {
      'title': 'Total Trips',
      'value': '05',
      'icon': Icons.luggage_outlined,
      'color': Color(0xFF20AFAF),
    },
    {
      'title': 'Upcoming',
      'value': '02',
      'icon': Icons.calendar_month_outlined,
      'color': Color(0xFF41AE7E),
    },
    {
      'title': 'Places Saved',
      'value': '12',
      'icon': Icons.bookmark_border_rounded,
      'color': Color(0xFFE5A642),
    },
    {
      'title': 'Journal Entries',
      'value': '08',
      'icon': Icons.menu_book_outlined,
      'color': Color(0xFF8B79C6),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Travel Overview',
          style: TextStyle(
            color: AppColors.darkNavy,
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
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.border),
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
                            color: AppColors.darkNavy,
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
                            color: AppColors.textSecondary,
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

// TRAVEL MEMORIES

class TravelMemories extends StatelessWidget {
  const TravelMemories({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Travel Memories',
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
                    content: Text('Travel Journal screen coming soon.'),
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/Journal_Entry.png',
                  width: 95,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Travel Experience',
                      style: TextStyle(
                        color: AppColors.darkNavy,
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
                            'Sri Lanka',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Capturing beautiful moments and unforgettable memories from my journey.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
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
                          'Recent Memory',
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
      ],
    );
  }
}
