
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditActivityScreen extends StatefulWidget {
  const EditActivityScreen({super.key});

  @override
  State<EditActivityScreen> createState() => _EditActivityScreenState();
}

class _EditActivityScreenState extends State<EditActivityScreen> {
  static const Color _primary = Color(0xFF006F63);
  static const Color _navy = Color(0xFF102D38);
  static const Color _muted = Color(0xFF82949D);
  static const Color _softBlue = Color(0xFFE2F2FC);

  final TextEditingController _nameController =
  TextEditingController(text: 'Ella Adventure');

  final TextEditingController _locationController =
  TextEditingController(text: 'Nine Arch Bridge, Demodara, Ella');

  final TextEditingController _descriptionController =
  TextEditingController(
    text:
    'A relaxing trip to explore the beautiful hill country of Sri Lanka, misty tea trails, and scenic waterfalls.',
  );

  final TextEditingController _notesController =
  TextEditingController(
    text:
    'Bring wide-angle camera lens, mosquito repellent, and cash for coconut stalls.',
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

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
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

    return '$hour:${minute} $period';
  }

  void _changeTrip() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change Trip',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.landscape_rounded,
                  color: _primary,
                ),
                title: const Text('Ella Adventure'),
                subtitle: const Text('12–15 December 2026'),
                trailing: const Icon(
                  Icons.check_circle,
                  color: _primary,
                ),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveChanges() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an activity name.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${_nameController.text.trim()} updated successfully.',
        ),
        backgroundColor: _primary,
      ),
    );

    context.pop();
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
              _buildDestinationImage(),
              const SizedBox(height: 27),
              _buildTripCard(),
              const SizedBox(height: 27),
              _buildActivityName(),
              const SizedBox(height: 27),
              _buildCategorySelector(),
              const SizedBox(height: 29),
              _buildLocation(),
              const SizedBox(height: 9),
              const _LocationMapPreview(),
              const SizedBox(height: 29),
              _buildSchedule(),
              const SizedBox(height: 29),
              _buildDescription(),
              const SizedBox(height: 29),
              _buildPackingNotes(),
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
              'Edit Activity',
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
          'Update your itinerary activity',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildDestinationImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: SizedBox(
        width: double.infinity,
        height: 176,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/Elle.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFD5E6DF),
                  child: const Icon(
                    Icons.landscape_rounded,
                    size: 65,
                    color: _primary,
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
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 13,
              right: 12,
              bottom: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CENTRAL HIGHLANDS',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Ella, Badulla District',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xAA344B4B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.cloud_outlined,
                          size: 13,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '23°C · Clear Sky',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ],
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

  Widget _buildTripCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'EDITING ACTIVITY IN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _primary,
                    letterSpacing: 1,
                  ),
                ),
              ),
              TextButton(
                onPressed: _changeTrip,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFEAF6FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 15,
                      color: Color(0xFF247D9B),
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Change',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF247D9B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Ella Adventure',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 16,
                color: _primary,
              ),
              SizedBox(width: 5),
              Text(
                'Day 1 – Arrival in Ella',
                style: TextStyle(
                  fontSize: 12,
                  color: _navy,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 8),
              Text(
                '•',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Sat, 12 Dec 2026',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64727A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFB1F5EA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.event_available_rounded,
                  size: 14,
                  color: _primary,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Current activity: Visit Nine Arch Bridge',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF00695C),
                      fontWeight: FontWeight.w500,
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
            separatorBuilder: (_, __) => const SizedBox(width: 9),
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
                        color: selected
                            ? Colors.white
                            : const Color(0xFF52616B),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : const Color(0xFF52616B),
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
        _textArea(_descriptionController, maxLines: 4),
      ],
    );
  }

  Widget _buildPackingNotes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Packing & Notes', optional: true),
        const SizedBox(height: 10),
        _textArea(_notesController, maxLines: 3),
      ],
    );
  }

  Widget _textArea(
      TextEditingController controller, {
        required int maxLines,
      }) {
    return Container(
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
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: 13,
          height: 1.5,
          color: _navy,
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Enter details...',
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildCost() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Cost & Attachments', optional: true),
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
                onPressed: _isSaving ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: const StadiumBorder(),
                ),
                child: _isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'Save Changes',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationMapPreview extends StatelessWidget {
  const _LocationMapPreview();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: double.infinity,
        height: 96,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(double.infinity, 96),
              painter: _MapPatternPainter(),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFFB74B4B),
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Nine Arch Bridge',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF173B4A),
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

class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..color = const Color(0xFFD9E9D9);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      background,
    );

    final green = Paint()
      ..color = const Color(0xFFBBD8C2)
      ..style = PaintingStyle.fill;

    final road = Paint()
      ..color = const Color(0xFFF5F0D9)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final thinRoad = Paint()
      ..color = const Color(0xFFB5C9B5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.2),
      43,
      green,
    );

    canvas.drawCircle(
      Offset(size.width * 0.87, size.height * 0.8),
      55,
      green,
    );

    final path1 = Path()
      ..moveTo(-10, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.15,
        size.width * 0.62,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.83,
        size.height * 0.85,
        size.width + 10,
        size.height * 0.2,
      );

    final path2 = Path()
      ..moveTo(size.width * 0.25, -10)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.5,
        size.width * 0.25,
        size.height + 10,
      );

    final path3 = Path()
      ..moveTo(size.width * 0.72, -10)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.4,
        size.width * 0.92,
        size.height + 10,
      );

    canvas.drawPath(path1, road);
    canvas.drawPath(path2, thinRoad);
    canvas.drawPath(path3, thinRoad);

    final riverPaint = Paint()
      ..color = const Color(0xFF9BC9D2)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final river = Path()
      ..moveTo(0, size.height * 0.15)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.4,
        size.width * 0.55,
        size.height * 0.05,
        size.width,
        size.height * 0.55,
      );

    canvas.drawPath(river, riverPaint);

    final smallRoad = Paint()
      ..color = const Color(0xFFD0C9A9)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(0, size.height * (0.15 + i * 0.2))
        ..quadraticBezierTo(
          size.width * 0.5,
          size.height * (0.35 + i * 0.08),
          size.width,
          size.height * (0.1 + i * 0.18),
        );

      canvas.drawPath(path, smallRoad);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
