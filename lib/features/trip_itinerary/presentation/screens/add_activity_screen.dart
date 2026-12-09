
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:atlas/core/services/activity_service.dart';
import 'package:atlas/core/services/trip_service.dart';


class AddActivityScreen extends StatefulWidget {
  final String tripId;
  final int day;

  const AddActivityScreen({
    super.key,
    required this.tripId,
    required this.day,
  });

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  static const Color _primary = Color(0xFF006F63);
  static const Color _navy = Color(0xFF102D38);
  static const Color _softBlue = Color(0xFFE2F2FC);


  final TripService _tripService = TripService();

  String _tripName = 'Loading trip...';
  bool _isLoadingTrip = true;

  @override
  void initState() {
    super.initState();
    _loadTrip();
  }

  Future<void> _loadTrip() async {
    try {
      final trip = await _tripService.getTrip(widget.tripId);

      if (!mounted) return;

      setState(() {
        _tripName = trip?['tripName']?.toString() ?? 'Trip not found';
        _isLoadingTrip = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _tripName = 'Unable to load trip';
        _isLoadingTrip = false;
      });
    }
  }



  final TextEditingController _nameController =
  TextEditingController(text: 'Ella Adventure');

  final TextEditingController _locationController =
  TextEditingController(text: 'Nine Arch Bridge, Demodara, Ella');

  final TextEditingController _descriptionController =
  TextEditingController(
    text:
    'A relaxing trip to explore the beautiful hill country of Sri Lanka, misty tea trails, and scenic waterfalls.',
  );

  final TextEditingController _costController =
  TextEditingController(text: '1500');

  final List<String> _categories = [
    'Sightseeing',
    'Hiking & Nature',
    'Food & Dining',
    'Adventure',
    'Culture',
    'Shopping',
    'Travel',
  ];

  final List<IconData> _categoryIcons = [
    Icons.check_circle_outline,
    Icons.hiking_rounded,
    Icons.restaurant_rounded,
    Icons.directions_bike_rounded,
    Icons.account_balance_rounded,
    Icons.shopping_bag_outlined,
    Icons.train_rounded,
  ];

  String _selectedCategory = 'Sightseeing';
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 30);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);

  bool _isAdding = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _selectTime({required bool isStart}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() {
        if (isStart) {
          _startTime = selected;
        } else {
          _endTime = selected;
        }
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  Future<void> _addActivity() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an activity name.'),
        ),
      );
      return;
    }

    final cost = double.tryParse(_costController.text.trim());

    if (cost == null || cost < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid activity cost.'),
        ),
      );
      return;
    }

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;

    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be later than start time.'),
        ),
      );
      return;
    }

    setState(() => _isAdding = true);

    try {
      await ActivityService().addActivity(
        tripId: widget.tripId,
        day: widget.day,
        name: _nameController.text,
        category: _selectedCategory,
        location: _locationController.text,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        description: _descriptionController.text,
        cost: cost,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_nameController.text.trim()} added to your itinerary.',
          ),
          backgroundColor: _primary,
        ),
      );

      context.pop(true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add activity: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildTripCard(),
              const SizedBox(height: 42),
              _buildActivityName(),
              const SizedBox(height: 27),
              _buildCategorySelector(),
              const SizedBox(height: 29),
              _buildLocation(),
              const SizedBox(height: 29),
              _buildSchedule(),
              const SizedBox(height: 29),
              _buildDescription(),
              const SizedBox(height: 29),
              _buildCost(),
              const SizedBox(height: 25),
              _buildBottomBar(),
            ],
          ),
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
                color: Color(0xFF173B4A),
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Add Activity',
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
          'Add Activity & Enhance Itinerary',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildTripCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ADDING TO TRIP',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: _primary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _tripName,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 16,
                color: _primary,
              ),
              const SizedBox(width: 5),
              Text(
                'Day ${widget.day}',
                style: const TextStyle(
                  fontSize: 12,
                  color: _navy,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_isLoadingTrip) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: _primary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityName() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Activity Name', required: true),
        const SizedBox(height: 10),
        _inputContainer(
          child: TextField(
            controller: _nameController,
            style: const TextStyle(
              fontSize: 14,
              color: _navy,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Enter activity name',
              prefixIcon: Icon(
                Icons.edit_note_rounded,
                color: Color(0xFF52646B),
                size: 21,
              ),
              contentPadding: EdgeInsets.symmetric(vertical: 17),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Category', required: true),
        const SizedBox(height: 10),
        SizedBox(
          height: 39,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = category == _selectedCategory;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: selected ? _primary : _softBlue,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _categoryIcons[index],
                        size: 15,
                        color: selected ? Colors.white : const Color(0xFF52616B),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : const Color(0xFF52616B),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Location', optional: true),
        const SizedBox(height: 10),
        _inputContainer(
          child: Row(
            children: [
              const SizedBox(width: 15),
              const Icon(
                Icons.search_rounded,
                size: 20,
                color: Color(0xFF75858C),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _locationController,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _navy,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    hintText: 'Enter activity location',
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  _locationController.clear();
                  setState(() {});
                },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 17,
                  color: Color(0xFF52646B),
                ),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFE2F2FC),
                  minimumSize: const Size(25, 25),
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Schedule & Timing',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Choose when your adventure begins and ends',
          style: TextStyle(
            fontSize: 10,
            color: Color(0xFF64727A),
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _timeCard(
                label: 'START TIME',
                time: _formatTime(_startTime),
                onTap: () => _selectTime(isStart: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _timeCard(
                label: 'END TIME',
                time: _formatTime(_endTime),
                onTap: () => _selectTime(isStart: false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _timeCard({
    required String label,
    required String time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 13, 10, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF78858A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.access_time_rounded,
              size: 19,
              color: _primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Description', optional: true),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 9,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: TextField(
            controller: _descriptionController,
            maxLines: 4,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: _navy,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Describe your activity...',
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCost() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Cost', optional: true),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(13, 13, 13, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ESTIMATED COST',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF78858A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text(
                    'LKR',
                    style: TextStyle(
                      fontSize: 14,
                      color: _primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _costController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _navy,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        hintText: 'Enter amount',
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              const Text(
                'Viaduct access & tea stall',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF78858A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(
      String title, {
        bool required = false,
        bool optional = false,
      }) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(
              color: Colors.red,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        const Spacer(),
        if (required)
          const Text(
            'Required',
            style: TextStyle(
              fontSize: 11,
              color: _primary,
            ),
          ),
        if (optional)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              'Optional',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFF526F80),
              ),
            ),
          ),
      ],
    );
  }

  Widget _inputContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 53),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 85,
            height: 52,
            child: OutlinedButton(
              onPressed: () => context.pop(),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _primary,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                elevation: 0,
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'Cancel',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isAdding ? null : _addActivity,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: const StadiumBorder(),
                ),
                child: _isAdding
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 19),
                    SizedBox(width: 5),
                    Text(
                      'Add to Itinerary',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
