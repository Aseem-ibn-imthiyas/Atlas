
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';


class TripItineraryScreen extends StatefulWidget {
  const TripItineraryScreen({super.key});

  @override
  State<TripItineraryScreen> createState() =>
      _TripItineraryScreenState();
}

class _TripItineraryScreenState extends State<TripItineraryScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _background = Color(0xFFF7FCFC);
  static const Color _muted = Color(0xFF82949D);
  static const Color _softBlue = Color(0xFFEAF6FD);

  int _selectedDay = 1;

  final TextEditingController _notesController =
  TextEditingController(
    text:
    'Remember to bring comfortable trail walking shoes, camera battery charger, and 1.5L water bottle for Little Adam’s Peak.',
  );

  final List<_ItineraryActivity> _activities = [
    _ItineraryActivity(
      day: 1,
      time: '08:30 AM – 10:30 AM',
      duration: '1.5 hrs',
      title: 'Visit Nine Arch Bridge',
      category: 'Sightseeing',
      location: 'Demodara, Ella',
      description:
      'Explore the famous colonial railway viaduct and watch the morning blue express train traverse the bridge.',
      image: 'assets/images/Elle.png',
      icon: Icons.check_rounded,
      status: 'Completed',
    ),
    _ItineraryActivity(
      day: 1,
      time: '11:30 AM – 01:00 PM',
      duration: '1.5 hrs',
      title: "Hike Little Adam's Peak",
      category: 'Hiking & Nature',
      location: 'Passara Road, Ella',
      description:
      'Moderate trail through verdant tea plantations with panoramic summit views over Ella Rock and the valley.',
      image: 'assets/images/Horton_Plains.png',
      icon: Icons.directions_walk_rounded,
      status: 'In Progress / Next Up',
    ),
    _ItineraryActivity(
      day: 1,
      time: '01:30 PM – 03:00 PM',
      duration: '1.5 hrs',
      title: 'Lunch & Chill at Café Chill',
      category: 'Food & Dining',
      location: 'Main Street, Ella',
      description:
      'Savor local Sri Lankan rice & curry, fresh passion fruit juice, and relax in open-air wicker seating.',
      image: 'assets/images/Elle.png',
      icon: Icons.restaurant_rounded,
      status: 'Planned',
    ),
    _ItineraryActivity(
      day: 2,
      time: '08:00 AM – 10:00 AM',
      duration: '2 hrs',
      title: 'Explore Ella Rock',
      category: 'Hiking & Nature',
      location: 'Ella, Sri Lanka',
      description:
      'Enjoy a scenic morning hike with beautiful views of the surrounding mountains.',
      image: 'assets/images/Horton_Plains.png',
      icon: Icons.directions_walk_rounded,
      status: 'Planned',
    ),
    _ItineraryActivity(
      day: 2,
      time: '11:00 AM – 01:00 PM',
      duration: '2 hrs',
      title: 'Visit Ravana Falls',
      category: 'Nature & Waterfalls',
      location: 'Ella–Wellawaya Road',
      description:
      'Discover one of Sri Lanka’s beautiful cascading waterfalls.',
      image: 'assets/images/Diyaluma_Falls.png',
      icon: Icons.water_drop_outlined,
      status: 'Planned',
    ),
    _ItineraryActivity(
      day: 3,
      time: '09:00 AM – 11:00 AM',
      duration: '2 hrs',
      title: 'Tea Estate Exploration',
      category: 'Culture & Nature',
      location: 'Ella, Sri Lanka',
      description:
      'Explore lush tea plantations and enjoy the peaceful hill country.',
      image: 'assets/images/Nuwareliya.png',
      icon: Icons.landscape_outlined,
      status: 'Planned',
    ),
    _ItineraryActivity(
      day: 4,
      time: '08:00 AM – 09:30 AM',
      duration: '1.5 hrs',
      title: 'Departure',
      category: 'Travel',
      location: 'Ella, Sri Lanka',
      description:
      'Pack your belongings and prepare for your journey home.',
      image: 'assets/images/Elle.png',
      icon: Icons.directions_car_outlined,
      status: 'Planned',
    ),
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  List<_ItineraryActivity> get _selectedActivities {
    return _activities
        .where((activity) => activity.day == _selectedDay)
        .toList();
  }

  int get _completedActivities {
    return _activities
        .where((activity) => activity.status == 'Completed')
        .length;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addActivity() {
    context.push('/add-activity');
  }

  void _editNotes() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            22,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Day Notes',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Write your notes...',
                  filled: true,
                  fillColor: _background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {});
                    _showMessage('Day notes updated.');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text('Save Notes'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                child: Image.asset(
                  'assets/images/Elle.png',
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Ella Adventure',
                            style: TextStyle(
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
                          child: const Text(
                            'Upcoming',
                            style: TextStyle(
                              color: _teal,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: _teal,
                          size: 13,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'Ella, Sri Lanka',
                          style: TextStyle(
                            fontSize: 10,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      '12 Dec – 15 Dec 2026',
                      style: TextStyle(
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
                    value: _completedActivities / 8,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFDDEFF7),
                    valueColor: const AlwaysStoppedAnimation(_teal),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Day $_selectedDay of 4',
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
              _smallTag('4 Days'),
              const SizedBox(width: 6),
              _smallTag('8 Activities'),
            ],
          ),
        ],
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
        TextButton(
          onPressed: () {
            _showMessage('Full itinerary view coming soon.');
          },
          child: Text(
            'View All (4)',
            style: TextStyle(
              color: _teal,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDaySelector() {
    final days = [
      {'day': 1, 'date': '12 Dec', 'subtitle': 'Sat · Arrival'},
      {'day': 2, 'date': '13 Dec', 'subtitle': 'Sun · Ravana'},
      {'day': 3, 'date': '14 Dec', 'subtitle': 'Mon · Tea Estate'},
      {'day': 4, 'date': '15 Dec', 'subtitle': 'Tue · Departure'},
    ];

    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final day = days[index];
          final dayNumber = day['day'] as int;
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
                    day['date'] as String,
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
                      '$count items',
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
    final dayDate = DateTime(2026, 12, 11 + _selectedDay);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Day $_selectedDay – ${_dayTitle(_selectedDay)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${DateFormat('EEEE, dd MMMM yyyy').format(dayDate)} · ${_selectedActivities.length} Activities Planned',
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF68777D),
                ),
              ),
            ],
          ),
        ),
        _roundAction(
          Icons.show_chart_rounded,
              () => _showMessage('Activity statistics coming soon.'),
        ),
        const SizedBox(width: 5),
        _roundAction(
          Icons.map_outlined,
              () => _showMessage('Day map coming soon.'),
        ),
      ],
    );
  }

  String _dayTitle(int day) {
    switch (day) {
      case 1:
        return 'Arrival & Iconic Viaduct';
      case 2:
        return 'Nature & Waterfall Exploration';
      case 3:
        return 'Tea Estate Experience';
      default:
        return 'Departure & Journey Home';
    }
  }

  Widget _roundAction(IconData icon, VoidCallback onTap) {
    return Material(
      color: _softBlue,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 19,
            color: _teal,
          ),
        ),
      ),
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
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: activity.time,
                        style: const TextStyle(
                          color: _teal,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: ' • ${activity.duration}',
                        style: const TextStyle(
                          color: Color(0xFF68777D),
                          fontSize: 11,
                        ),
                      ),
                    ],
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
                      context.push('/view-activity');
                      break;

                    case 'edit':
                      context.push('/edit-activity');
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
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    activity.image,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        width: 52,
                        height: 52,
                        color: const Color(0xFFDDEFF7),
                        child: const Icon(
                          Icons.image_outlined,
                          color: _teal,
                        ),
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
                              activity.location,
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
                onPressed: () => context.push('/view-activity'),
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

  // ACTIVITY DETAILS

  void _showActivityDetails(_ItineraryActivity activity) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  activity.image,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                activity.title,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                activity.description,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${activity.time} · ${activity.duration}',
                style: const TextStyle(
                  color: _teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteActivity(_ItineraryActivity activity) {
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
              onPressed: () {
                setState(() {
                  _activities.remove(activity);
                });
                Navigator.pop(dialogContext);
                _showMessage('Activity removed from itinerary.');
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
              TextButton.icon(
                onPressed: _editNotes,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 13,
                ),
                label: const Text(
                  'Edit Notes',
                  style: TextStyle(fontSize: 10),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: _teal,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Color(0xFF168B9A),
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _notesController.text,
                    style: const TextStyle(
                      color: Color(0xFF53636A),
                      fontSize: 10,
                      height: 1.5,
                    ),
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

class _ItineraryActivity {
  final int day;
  final String time;
  final String duration;
  final String title;
  final String category;
  final String location;
  final String description;
  final String image;
  final IconData icon;
  final String status;

  const _ItineraryActivity({
    required this.day,
    required this.time,
    required this.duration,
    required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.image,
    required this.icon,
    required this.status,
  });
}
