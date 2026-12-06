
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// -----------------------------------------------------------------------------
// CREATE TRIP SCREEN
// -----------------------------------------------------------------------------

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _tripNameController =
  TextEditingController(text: 'Ella Adventure');

  final TextEditingController _descriptionController =
  TextEditingController(
    text:
    'A relaxing trip to explore the beautiful hill country of Sri Lanka, misty tea trails, and scenic waterfalls.',
  );

  final TextEditingController _notesController =
  TextEditingController(
    text:
    'Remember to bring comfortable shoes, rain jacket, and camera.',
  );

  String _selectedTripType = 'Adventure';
  String _selectedTraveller = 'Partner';
  final String _selectedDestination = 'Ella';

  bool _isSaving = false;
  bool _isSaved = false;

  @override
  void dispose() {
    _tripNameController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveTrip() {
    if (_tripNameController.text.trim().isEmpty) {
      _showMessage('Please enter a trip name.');
      return;
    }

    setState(() {
      _isSaved = !_isSaved;
    });

    _showMessage(
      _isSaved
          ? 'Trip saved successfully.'
          : 'Trip removed from saved.',
    );
  }

  Future<void> _addTrip() async {
    if (_tripNameController.text.trim().isEmpty) {
      _showMessage('Please enter a trip name.');
      return;
    }

    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    _showMessage(
      '$_selectedTripType trip with $_selectedTraveller added successfully.',
    );
  }

  void _chooseDestination() {
    _showMessage('Destination selection coming soon.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCFC),
      body: SafeArea(
        bottom: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 28,
                          height: 32,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Color(0xFF173B4A),
                              size: 23,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Create Trip',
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
                      'Plan your next adventure',
                      style: TextStyle(
                        color: Color(0xFF555555),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
                const TripCoverPhoto(),
                const SizedBox(height: 29),

                TripNameField(controller: _tripNameController),
                const SizedBox(height: 29),

                SelectedDestinationCard(
                  destination: _selectedDestination,
                  onChange: _chooseDestination,
                  onChooseDifferent: _chooseDestination,
                ),
                const SizedBox(height: 29),

                const TravelDatePicker(),
                const SizedBox(height: 29),

                TripDescriptionField(controller: _descriptionController),
                const SizedBox(height: 29),

                TripTypeSelector(
                  onChanged: (value) {
                    setState(() {
                      _selectedTripType = value;
                    });
                  },
                ),
                const SizedBox(height: 29),

                TravellingWithSelector(
                  onChanged: (value) {
                    setState(() {
                      _selectedTraveller = value;
                    });
                  },
                ),
                const SizedBox(height: 29),

                AdditionalNotesField(controller: _notesController),

                const SizedBox(height: 24),

                // Action Bottom Bar inside scroll area
                CreateTripBottomBar(
                  isSaving: _isSaving,
                  isSaved: _isSaved,
                  onSave: _saveTrip,
                  onAddToTrip: _addTrip,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TRIP COVER PHOTO
// -----------------------------------------------------------------------------

class TripCoverPhoto extends StatelessWidget {
  final VoidCallback? onChooseImage;

  const TripCoverPhoto({
    super.key,
    this.onChooseImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: const DecorationImage(
          image: AssetImage('assets/images/Elle.png'),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.35, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.02),
                    Colors.black.withValues(alpha: 0.12),
                    Colors.black.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: ElevatedButton.icon(
              onPressed: onChooseImage ??
                      () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Image selection coming soon'),
                      ),
                    );
                  },
              icon: const Icon(
                Icons.camera_alt_outlined,
                size: 19,
              ),
              label: const Text('Choose Image'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF173B4A),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 11,
                ),
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const Positioned(
            left: 16,
            bottom: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '● COVER PHOTO',
                  style: TextStyle(
                    color: Color(0xFF7AF0DC),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Personalise your journey',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Set the visual mood for this escape',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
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

// -----------------------------------------------------------------------------
// TRIP NAME FIELD
// -----------------------------------------------------------------------------

class TripNameField extends StatelessWidget {
  final TextEditingController controller;

  const TripNameField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text.rich(
          TextSpan(
            text: 'Trip Name ',
            children: [
              TextSpan(
                text: '*',
                style: TextStyle(color: Color(0xFFE05252)),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF173B4A),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'Enter your trip name',
            prefixIcon: const Icon(
              Icons.edit_note_rounded,
              color: Color(0xFF82949D),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFF0F3F4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF20AFAF),
                width: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// SELECTED DESTINATION CARD
// -----------------------------------------------------------------------------

class SelectedDestinationCard extends StatelessWidget {
  final String destination;
  final String district;
  final String image;
  final VoidCallback? onChange;
  final VoidCallback? onChooseDifferent;

  const SelectedDestinationCard({
    super.key,
    this.destination = 'Ella',
    this.district = 'Badulla District, Sri Lanka',
    this.image = 'assets/images/Elle.png',
    this.onChange,
    this.onChooseDifferent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text.rich(
              TextSpan(
                text: 'Destination ',
                children: [
                  TextSpan(
                    text: '*',
                    style: TextStyle(color: Color(0xFFE05252)),
                  ),
                ],
              ),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF173B4A),
              ),
            ),
            const Text(
              '1 Selected',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF168B7F),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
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
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.asset(
                  image,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            destination,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF173B4A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified,
                          color: Color(0xFF168B7F),
                          size: 16,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      district,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF82949D),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onChange ?? () {},
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFE4F4FC),
                  foregroundColor: const Color(0xFF167C83),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 34),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        SizedBox(
          width: double.infinity,
          height: 43,
          child: OutlinedButton.icon(
            onPressed: onChooseDifferent ?? () {},
            icon: const Icon(Icons.explore_outlined, size: 17),
            label: const Text('Choose Different Destination'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEAF6FD),
              foregroundColor: const Color(0xFF167C83),
              side: BorderSide.none,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// TRAVEL DATE PICKER
// -----------------------------------------------------------------------------

class TravelDatePicker extends StatefulWidget {
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final ValueChanged<DateTime>? onStartDateChanged;
  final ValueChanged<DateTime>? onEndDateChanged;

  const TravelDatePicker({
    super.key,
    this.initialStartDate,
    this.initialEndDate,
    this.onStartDateChanged,
    this.onEndDateChanged,
  });

  @override
  State<TravelDatePicker> createState() => _TravelDatePickerState();
}

class _TravelDatePickerState extends State<TravelDatePicker> {
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate ?? DateTime(2026, 12, 12);
    _endDate = widget.initialEndDate ?? DateTime(2026, 12, 15);
  }

  int get _days => _endDate.difference(_startDate).inDays + 1;

  int get _nights => _endDate.difference(_startDate).inDays;

  Future<void> _selectDate(bool isStart) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF20AFAF),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF173B4A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    setState(() {
      if (isStart) {
        _startDate = selectedDate;

        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
          widget.onEndDateChanged?.call(_endDate);
        }
      } else {
        if (!selectedDate.isAfter(_startDate)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('End date must be after the start date.'),
            ),
          );
          return;
        }

        _endDate = selectedDate;
      }
    });

    if (isStart) {
      widget.onStartDateChanged?.call(_startDate);
    } else {
      widget.onEndDateChanged?.call(_endDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Travel Dates',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF173B4A),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose when your adventure begins and ends',
          style: TextStyle(
            fontSize: 10,
            color: Color(0xFF82949D),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: _DateCard(
                label: 'START DATE',
                date: _startDate,
                onTap: () => _selectDate(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DateCard(
                label: 'END DATE',
                date: _endDate,
                onTap: () => _selectDate(false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE1F4FC),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 17,
                color: Color(0xFF167C83),
              ),
              const SizedBox(width: 7),
              Text(
                '$_days Days',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF167C83),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '•',
                style: TextStyle(color: Color(0xFF9ABFC5)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${DateFormat('dd MMM').format(_startDate)} – ${DateFormat('dd MMM yyyy').format(_endDate)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF477D82),
                  ),
                ),
              ),
              Text(
                '$_nights NIGHTS',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF167C83),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateCard extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DateCard({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFF0F3F4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF82949D),
                    letterSpacing: 0.5,
                  ),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 17,
                  color: Color(0xFF168B7F),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              DateFormat('dd MMM yyyy').format(date),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF173B4A),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              DateFormat('EEEE').format(date),
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF168B7F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TRIP DESCRIPTION FIELD
// -----------------------------------------------------------------------------

class TripDescriptionField extends StatelessWidget {
  final TextEditingController controller;

  const TripDescriptionField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Trip Description',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF173B4A),
              ),
            ),
            _optionalLabel(),
          ],
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          minLines: 3,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Describe your upcoming adventure...',
            hintStyle: const TextStyle(
              fontSize: 12,
              color: Color(0xFF9AA9AE),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFF0F3F4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF20AFAF),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _optionalLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F4FC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Optional',
        style: TextStyle(
          fontSize: 10,
          color: Color(0xFF477D82),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TRIP TYPE SELECTOR
// -----------------------------------------------------------------------------

class TripTypeSelector extends StatefulWidget {
  final ValueChanged<String>? onChanged;

  const TripTypeSelector({
    super.key,
    this.onChanged,
  });

  @override
  State<TripTypeSelector> createState() => _TripTypeSelectorState();
}

class _TripTypeSelectorState extends State<TripTypeSelector> {
  String _selectedType = 'Adventure';

  final List<String> _types = [
    'Adventure',
    'Relaxation',
    'Family',
    'Friends',
    'Solo',
    'Cultural',
    'Road Trip',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Trip Type',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF173B4A),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose the style of your adventure',
          style: TextStyle(
            fontSize: 10,
            color: Color(0xFF82949D),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 9,
          children: _types.map((type) {
            final isSelected = _selectedType == type;

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedType = type;
                });
                widget.onChanged?.call(type);
              },
              borderRadius: BorderRadius.circular(30),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF7AE8D8)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    if (!isSelected)
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      const Icon(
                        Icons.check,
                        size: 14,
                        color: Color(0xFF167C83),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      type,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: const Color(0xFF173B4A),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// TRAVELLING WITH SELECTOR
// -----------------------------------------------------------------------------

class TravellingWithSelector extends StatefulWidget {
  final ValueChanged<String>? onChanged;

  const TravellingWithSelector({
    super.key,
    this.onChanged,
  });

  @override
  State<TravellingWithSelector> createState() =>
      _TravellingWithSelectorState();
}

class _TravellingWithSelectorState
    extends State<TravellingWithSelector> {
  String _selected = 'Partner';

  final List<_TravellerOption> _options = [
    _TravellerOption('Solo', Icons.person_outline),
    _TravellerOption('Partner', Icons.favorite),
    _TravellerOption('Friends', Icons.groups_outlined),
    _TravellerOption('Family', Icons.home_outlined),
    _TravellerOption('Group', Icons.flag_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Travelling With',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF173B4A),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Who are you travelling with?',
          style: TextStyle(
            fontSize: 10,
            color: Color(0xFF82949D),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 10,
          children: _options.map((option) {
            final isSelected = _selected == option.label;

            return InkWell(
              onTap: () {
                setState(() {
                  _selected = option.label;
                });
                widget.onChanged?.call(option.label);
              },
              borderRadius: BorderRadius.circular(30),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF087F70)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    if (!isSelected)
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      option.icon,
                      size: 15,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF53666D),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      option.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF173B4A),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TravellerOption {
  final String label;
  final IconData icon;

  const _TravellerOption(this.label, this.icon);
}

// -----------------------------------------------------------------------------
// ADDITIONAL NOTES FIELD
// -----------------------------------------------------------------------------

class AdditionalNotesField extends StatelessWidget {
  final TextEditingController controller;

  const AdditionalNotesField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Additional Notes',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF173B4A),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE4F4FC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Optional',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF477D82),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Add any additional information...',
            hintStyle: const TextStyle(
              fontSize: 12,
              color: Color(0xFF9AA9AE),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFF0F3F4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF20AFAF),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// CREATE TRIP BOTTOM BAR
// -----------------------------------------------------------------------------

class CreateTripBottomBar extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback onAddToTrip;
  final bool isSaving;
  final bool isSaved;

  const CreateTripBottomBar({
    super.key,
    required this.onSave,
    required this.onAddToTrip,
    this.isSaving = false,
    this.isSaved = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FCFC),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: OutlinedButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: Icon(
                isSaved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 19,
              ),
              label: Text(isSaved ? 'Saved' : 'Save'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF087F70),
                backgroundColor: Colors.white,
                side: BorderSide.none,
                minimumSize: const Size(0, 52),
                shape: const StadiumBorder(),
                elevation: 1,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : onAddToTrip,
              icon: const Icon(Icons.add, size: 20),
              label: Text(isSaving ? 'Saving...' : 'Add to Trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF087F70),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF9ABDB8),
                minimumSize: const Size(0, 52),
                elevation: 2,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
