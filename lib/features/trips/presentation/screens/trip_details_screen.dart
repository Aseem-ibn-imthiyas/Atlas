import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              const TripHeroCard(),
              const SizedBox(height: 18),
              const TripInformation(),
              const SizedBox(height: 14),
              const TripProgressCard(),
              const SizedBox(height: 24),
              TripItinerary(
                onViewFullItinerary: () =>
                    _showMessage(context, 'Full itinerary coming soon.'),
                onAddActivity: (day) =>
                    _showMessage(context, 'Add activity to Day $day coming soon.'),
              ),
              const SizedBox(height: 24),
              TripDestinations(
                onDestinationTap: () =>
                    _showMessage(context, 'Destination details coming soon.'),
                onAddDestination: () =>
                    _showMessage(context, 'Add destination coming soon.'),
              ),
              const SizedBox(height: 24),
              const TripTravelDetails(),
              const SizedBox(height: 24),
              const TripNotesCard(),
              const SizedBox(height: 24),
              TripMemories(
                onMemoryTap: () =>
                    _showMessage(context, 'Journal entry details coming soon.'),
                onOpenJournal: () =>
                    _showMessage(context, 'Travel Journal coming soon.'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/edit-trip'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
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
  final int photoCount;
  final VoidCallback? onCameraTap;

  const TripHeroCard({
    super.key,
    this.image = 'assets/images/Sigiriya.png',
    this.location = 'Nine Arch Viaduct • Central Highlands',
    this.status = 'Upcoming',
    this.photoCount = 8,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 196,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.circle, size: 7, color: Color(0xFF20AFAF)),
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
            top: 11,
            right: 12,
            child: Material(
              color: Colors.white.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onCameraTap ??
                        () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Photo gallery coming soon.'),
                      ),
                    ),
                child: const SizedBox(
                  width: 35,
                  height: 35,
                  child: Icon(
                    Icons.camera_alt_outlined,
                    size: 18,
                    color: Color(0xFF173B4A),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 13,
            child: Row(
              children: [
                const Icon(Icons.train_rounded,
                    size: 13, color: Color(0xFF7AF0DC)),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.photo_library_outlined,
                    size: 13, color: Color(0xFF7AF0DC)),
                const SizedBox(width: 4),
                Text(
                  '$photoCount photos',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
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
            const SizedBox(width: 7),
            _categoryChip(tripCategory, const Color(0xFFE4F4FC)),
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

  ItineraryDaySelector({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
    DateTime? startDate,
    this.totalDays = 4,
  }) : startDate = startDate ?? DateTime(2026, 12, 12);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalDays, (index) {
        final day = index + 1;
        final date = startDate.add(Duration(days: index));
        final selected = selectedDay == day;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == totalDays - 1 ? 0 : 5),
            child: InkWell(
              onTap: () => onDaySelected(day),
              borderRadius: BorderRadius.circular(15),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF087F70) : Colors.white,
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
                    Text('DAY $day',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          color: selected
                              ? Colors.white70
                              : const Color(0xFF82949D),
                        )),
                    const SizedBox(height: 4),
                    Text(DateFormat('MMM dd').format(date),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : const Color(0xFF173B4A),
                        )),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF36A99A)
                            : const Color(0xFFE4F4FC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _itemCount(day),
                        style: TextStyle(
                          fontSize: 9,
                          color: selected
                              ? Colors.white
                              : const Color(0xFF477D82),
                          fontWeight: FontWeight.w500,
                        ),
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

  String _itemCount(int day) {
    const counts = {1: 3, 2: 2, 3: 2, 4: 1};
    final count = counts[day] ?? 0;
    return '$count ${count == 1 ? 'item' : 'items'}';
  }
}

class ItineraryActivityItem extends StatelessWidget {
  final String image;
  final String time;
  final String category;
  final String title;
  final String description;
  final String status;
  final IconData statusIcon;

  const ItineraryActivityItem({
    super.key,
    required this.image,
    required this.time,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
    required this.statusIcon,
  });

  @override
  Widget build(BuildContext context) {
    final done = status == 'Done';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F3F4))),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(image, width: 49, height: 53, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$time  •  $category',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF168B7F),
                      fontWeight: FontWeight.w500,
                    )),
                const SizedBox(height: 4),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF173B4A),
                    )),
                const SizedBox(height: 3),
                Text(description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
                      height: 1.3,
                      color: Color(0xFF82949D),
                    )),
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
                  color: done
                      ? const Color(0xFF7AE8D8)
                      : const Color(0xFFEAF6FD),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusIcon,
                  size: 15,
                  color: done
                      ? const Color(0xFF087F70)
                      : const Color(0xFF168B9A),
                ),
              ),
              const SizedBox(height: 4),
              Text(status,
                  style: TextStyle(
                    fontSize: 9,
                    color: done
                        ? const Color(0xFF168B7F)
                        : const Color(0xFF82949D),
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class TripItinerary extends StatefulWidget {
  final VoidCallback? onViewFullItinerary;
  final ValueChanged<int>? onAddActivity;

  const TripItinerary({super.key, this.onViewFullItinerary, this.onAddActivity});

  @override
  State<TripItinerary> createState() => _TripItineraryState();
}

class _TripItineraryState extends State<TripItinerary> {
  int _selectedDay = 1;

  final Map<int, List<Map<String, dynamic>>> _activities = {
    1: [
      {
        'time': '09:00 AM',
        'category': 'Sightseeing',
        'title': 'Visit Nine Arch Bridge',
        'description': 'Watch the morning blue express pass',
        'image': 'assets/images/Elle.png',
        'status': 'Done',
        'icon': Icons.check_rounded,
      },
      {
        'time': '11:30 AM',
        'category': 'Hiking · 2.5 hrs',
        'title': "Hike Little Adam's Peak",
        'description': 'Panoramic tea estate trail & zip-line point',
        'image': 'assets/images/Horton_Plains.png',
        'status': 'Next',
        'icon': Icons.navigation_outlined,
      },
      {
        'time': '01:30 PM',
        'category': 'Food & Dining',
        'title': 'Lunch at Café Chill, Ella',
        'description': 'Table reserved for 2 • Main Street',
        'image': 'assets/images/Unawattuna.png',
        'status': 'Planned',
        'icon': Icons.restaurant_rounded,
      },
    ],
    2: [
      {
        'time': '08:30 AM',
        'category': 'Sightseeing',
        'title': 'Explore Ravana Falls',
        'description': 'Enjoy the scenic waterfall views',
        'image': 'assets/images/Diyaluma_Falls.png',
        'status': 'Planned',
        'icon': Icons.water_drop_outlined,
      },
      {
        'time': '11:00 AM',
        'category': 'Adventure',
        'title': 'Visit Ella Rock',
        'description': 'Discover the beautiful mountain landscape',
        'image': 'assets/images/Elle.png',
        'status': 'Planned',
        'icon': Icons.hiking_rounded,
      },
    ],
    3: [
      {
        'time': '09:00 AM',
        'category': 'Nature',
        'title': 'Tea Plantation Visit',
        'description': 'Explore the local tea gardens',
        'image': 'assets/images/Nuwareliya.png',
        'status': 'Planned',
        'icon': Icons.eco_outlined,
      },
      {
        'time': '02:00 PM',
        'category': 'Sightseeing',
        'title': 'Explore the Highlands',
        'description': 'Enjoy scenic mountain views',
        'image': 'assets/images/Horton_Plains.png',
        'status': 'Planned',
        'icon': Icons.landscape_outlined,
      },
    ],
    4: [
      {
        'time': '10:00 AM',
        'category': 'Travel',
        'title': 'Return Journey',
        'description': 'Prepare for your journey back home',
        'image': 'assets/images/Nuwaraeliya.png',
        'status': 'Planned',
        'icon': Icons.train_rounded,
      },
    ],
  };

  void _openFullItinerary() => context.push('/trip-itinerary');

  @override
  Widget build(BuildContext context) {
    final activities = _activities[_selectedDay] ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Your Itinerary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF173B4A),
                )),
            TextButton(
              onPressed: _openFullItinerary,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                children: [
                  Text('Full Timeline',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF168B7F),
                        fontWeight: FontWeight.w600,
                      )),
                  Icon(Icons.arrow_forward_rounded,
                      size: 13, color: Color(0xFF168B7F)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text('Curated daily plans for this adventure',
            style: TextStyle(fontSize: 10, color: Color(0xFF82949D))),
        const SizedBox(height: 13),
        ItineraryDaySelector(
          selectedDay: _selectedDay,
          onDaySelected: (day) => setState(() => _selectedDay = day),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.circle, size: 9, color: Color(0xFF087F70)),
            const SizedBox(width: 7),
            Expanded(
              child: Text('Day $_selectedDay · ${_dayDate(_selectedDay)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF173B4A),
                  )),
            ),
            Text('${activities.length} Activities planned',
                style: const TextStyle(
                    fontSize: 9, color: Color(0xFF82949D))),
          ],
        ),
        const SizedBox(height: 7),
        ...activities.map(
              (activity) => ItineraryActivityItem(
            image: activity['image'] as String,
            time: activity['time'] as String,
            category: activity['category'] as String,
            title: activity['title'] as String,
            description: activity['description'] as String,
            status: activity['status'] as String,
            statusIcon: activity['icon'] as IconData,
          ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          width: double.infinity,
          height: 43,
          child: ElevatedButton.icon(
            onPressed: _openFullItinerary,
            icon: const SizedBox.shrink(),
            label: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('View Full Itinerary'),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF061E27),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: () {
              if (widget.onAddActivity != null) {
                widget.onAddActivity!(_selectedDay);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Add Activity selected')),
                );
              }
            },
            icon: const Icon(Icons.add, size: 17, color: Color(0xFF168B7F)),
            label: Text('Add Activity to Day $_selectedDay',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF168B7F),
                  fontWeight: FontWeight.w500,
                )),
          ),
        ),
      ],
    );
  }

  String _dayDate(int day) {
    final date = DateTime(2026, 12, 12).add(Duration(days: day - 1));
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} Dec 2026';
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
  final String travelCategory;

  const TripTravelDetails({
    super.key,
    this.travellingWith = 'Partner',
    this.tripStyle = 'Adventure',
    this.travellerCount = '2 Travelers',
    this.travelCategory = 'Trails & Culture',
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
                subtitle: travelCategory,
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
