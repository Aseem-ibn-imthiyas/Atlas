
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:atlas/core/services/journal_service.dart';
import 'package:atlas/core/services/trip_service.dart';

class EditJournalEntryScreen extends StatefulWidget {
  final String journalId;

  const EditJournalEntryScreen({
    super.key,
    required this.journalId,
  });

  @override
  State<EditJournalEntryScreen> createState() =>
      _EditJournalEntryScreenState();
}

class _EditJournalEntryScreenState extends State<EditJournalEntryScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _background = Color(0xFFF7FCFC);
  static const Color _muted = Color(0xFF82949D);
  static const Color _lightBlue = Color(0xFFEAF6FD);

  final JournalService _journalService = JournalService();
  final TripService _tripService = TripService();

  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoading = true;
  bool _isUpdating = false;

  File? _selectedCoverImage;
  String? _existingCoverImage;

  List<Map<String, dynamic>> _trips = [];

  String? _selectedTripId;
  String? _selectedTripName;

  final TextEditingController _titleController =
  TextEditingController();

  final TextEditingController _descriptionController =
  TextEditingController();

  final TextEditingController _locationController =
  TextEditingController();

  final List<String> _availableTags = [
    'Adventure',
    'Nature',
    'Culture',
    'Family',
    'Food',
    'Relaxation',
  ];

  final List<String> _selectedTags = [];

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadJournalEntry();
  }

  Future<void> _loadJournalEntry() async {
    try {
      final results = await Future.wait([
        _journalService.getJournalEntry(widget.journalId),
        _tripService.getTrips(),
      ]);

      final journal = results[0] as Map<String, dynamic>?;
      final trips = results[1] as List<Map<String, dynamic>>;

      if (journal == null) {
        throw Exception('Journal entry not found.');
      }

      final journalDate = journal['journalDate'] is Timestamp
          ? (journal['journalDate'] as Timestamp).toDate()
          : DateTime.now();

      final tags = List<String>.from(journal['tags'] ?? []);

      if (!mounted) return;

      setState(() {
        _trips = trips;

        _titleController.text = journal['title'] ?? '';
        _descriptionController.text = journal['description'] ?? '';
        _locationController.text = journal['location'] ?? '';

        _selectedTripId = journal['tripId']?.toString();
        _selectedTripName = journal['tripName']?.toString();

        _selectedDate = journalDate;

        _selectedTags
          ..clear()
          ..addAll(tags);

        for (final tag in tags) {
          if (!_availableTags.contains(tag)) {
            _availableTags.add(tag);
          }
        }

        _existingCoverImage = journal['coverImage']?.toString();

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load journal entry: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  String get _formattedDate {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[_selectedDate.weekday - 1]}, '
        '${_selectedDate.day} '
        '${months[_selectedDate.month - 1]} '
        '${_selectedDate.year}';
  }

  Future<void> _selectDate() async {
    if (_selectedTripId == null) return;

    final trip = _trips.firstWhere(
          (trip) => trip['id'] == _selectedTripId,
    );

    final startDate = (trip['startDate'] as dynamic).toDate();
    final endDate = (trip['endDate'] as dynamic).toDate();

    DateTime initialDate = _selectedDate;

    if (initialDate.isBefore(startDate)) {
      initialDate = startDate;
    } else if (initialDate.isAfter(endDate)) {
      initialDate = endDate;
    }

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: startDate,
      lastDate: endDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _teal,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _selectedDate = selected);
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  void _addCustomTag() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Custom Tag'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter tag name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final tag = controller.text.trim();

              if (tag.isNotEmpty) {
                setState(() {
                  if (!_availableTags.contains(tag)) {
                    _availableTags.add(tag);
                  }
                  if (!_selectedTags.contains(tag)) {
                    _selectedTags.add(tag);
                  }
                });
              }

              Navigator.pop(dialogContext);
              controller.dispose();
            },
            child: const Text(
              'Add',
              style: TextStyle(color: _teal),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      final directory = await getApplicationDocumentsDirectory();

      final imageDirectory = Directory(
        '${directory.path}/journal_images',
      );

      if (!await imageDirectory.exists()) {
        await imageDirectory.create(recursive: true);
      }

      final extension = image.path.contains('.')
          ? image.path.split('.').last
          : 'jpg';

      final fileName =
          'journal_${DateTime.now().microsecondsSinceEpoch}.$extension';

      final savedImage = await File(image.path).copy(
        '${imageDirectory.path}/$fileName',
      );

      if (!mounted) return;

      setState(() {
        _selectedCoverImage = savedImage;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save selected image.'),
        ),
      );
    }
  }

  Future<void> _updateJournalEntry() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a journal title.'),
        ),
      );
      return;
    }

    if (_selectedTripId == null || _selectedTripName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a trip first.'),
        ),
      );
      return;
    }

    setState(() => _isUpdating = true);

    try {
      await _journalService.updateJournalEntry(
        journalId: widget.journalId,
        updates: {
          'tripId': _selectedTripId,
          'tripName': _selectedTripName,
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'journalDate': Timestamp.fromDate(_selectedDate),
          'location': _locationController.text.trim(),
          'tags': List<String>.from(_selectedTags),
          'coverImage': _selectedCoverImage?.path ??
              _existingCoverImage ??
              '',
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Journal entry updated successfully!'),
        ),
      );

      context.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update journal entry: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: _teal,
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 32, 35, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 34),
              _buildCoverImage(),
              const SizedBox(height: 29),
              _buildTitleField(),
              const SizedBox(height: 29),
              _buildDescriptionField(),
              const SizedBox(height: 32),
              _buildDateSection(),
              const SizedBox(height: 30),
              _buildTripSelection(),
              const SizedBox(height: 35),
              _buildLocationSection(),
              const SizedBox(height: 34),
              _buildTagsSection(),

              const SizedBox(height: 24),

              // Action Bottom Bar inside scroll area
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
                color: _navy,
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Edit Journal',
              style: TextStyle(
                color: Colors.black,
                fontSize: 27,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Edit captured moment from your journey.',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildCoverImage() {
    final String? imagePath = _selectedCoverImage?.path ??
        (_existingCoverImage?.isNotEmpty == true
            ? _existingCoverImage
            : null);

    ImageProvider imageProvider;

    if (_selectedCoverImage != null) {
      imageProvider = FileImage(_selectedCoverImage!);
    } else if (imagePath != null &&
        File(imagePath).existsSync()) {
      imageProvider = FileImage(File(imagePath));
    } else if (imagePath != null &&
        imagePath.startsWith('assets/')) {
      imageProvider = AssetImage(imagePath);
    } else {
      imageProvider = const AssetImage(
        'assets/images/Nuwareliya.png',
      );
    }

    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        image: DecorationImage(
          image: imageProvider,
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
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
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 9,
            right: 8,
            child: Material(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(25),
              child: InkWell(
                onTap: _chooseImage,
                borderRadius: BorderRadius.circular(25),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.photo_camera_outlined,
                        size: 17,
                        color: _teal,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Choose Image',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 13,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TRAVEL MEMORY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  _selectedTripName ?? 'Your Journey',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Journal Title', required: true),
        const SizedBox(height: 10),
        _inputContainer(
          height: 54,
          child: Row(
            children: [
              const Icon(
                Icons.edit_note,
                color: Color(0xFF555555),
                size: 21,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: TextField(
                  controller: _titleController,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _navy,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Enter journal title',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Description'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
              ),
            ],
          ),
          child: TextField(
            controller: _descriptionController,
            maxLines: 3,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: _navy,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Write about your travel experience...',
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Journal Date'),
        const SizedBox(height: 13),
        GestureDetector(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD4FAF3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: _teal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formattedDate,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _selectedTripName ?? 'No associated trip',
                        style: const TextStyle(
                          color: Color(0xFF666666),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  color: _teal,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTripSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Associated Trip'),
        const SizedBox(height: 10),
        _inputContainer(
          height: 54,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _trips.any(
                    (trip) => trip['id'] == _selectedTripId,
              )
                  ? _selectedTripId
                  : null,
              isExpanded: true,
              hint: const Text(
                'Select a trip',
                style: TextStyle(
                  color: _muted,
                  fontSize: 14,
                ),
              ),
              items: _trips.map((trip) {
                return DropdownMenuItem<String>(
                  value: trip['id'].toString(),
                  child: Text(
                    trip['tripName']?.toString() ?? 'Unnamed Trip',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 14,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                final trip = _trips.firstWhere(
                      (trip) => trip['id'] == value,
                );

                setState(() {
                  _selectedTripId = value;
                  _selectedTripName =
                      trip['tripName']?.toString();
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _sectionLabel('Location')),
            const Text(
              'Optional',
              style: TextStyle(
                color: _muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _inputContainer(
          height: 51,
          child: Row(
            children: [
              const Icon(
                Icons.search,
                color: Color(0xFF777777),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _locationController,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 14,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Search location',
                    isDense: true,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _locationController.clear(),
                child: const CircleAvatar(
                  radius: 12,
                  backgroundColor: _lightBlue,
                  child: Icon(
                    Icons.close,
                    color: _navy,
                    size: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 97,
            width: double.infinity,
            color: const Color(0xFFE2EEE7),
            child: Stack(
              children: [
                CustomPaint(
                  size: const Size(double.infinity, 97),
                  painter: _MapPreviewPainter(),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 15,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Nine Arch Bridge',
                          style: TextStyle(
                            color: _navy,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tags',
          style: TextStyle(
            color: _navy,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Text(
          'Select tags to categorize your memory',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            ..._availableTags.map((tag) {
              final selected = _selectedTags.contains(tag);

              return GestureDetector(
                onTap: () => _toggleTag(tag),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF79E8D9)
                        : _background,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected) ...[
                        const Icon(
                          Icons.check,
                          size: 14,
                          color: _teal,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        tag,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? _navy : const Color(0xFF555555),
                          fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            GestureDetector(
              onTap: _addCustomTag,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _lightBlue,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Text(
                  '+ Custom Tag',
                  style: TextStyle(
                    color: Color(0xFF087F9B),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionLabel(String label, {bool required = false}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: _navy,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(text: label),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget _inputContainer({
    required double height,
    required Widget child,
  }) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () => context.pop(),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _teal,
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 52),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 2,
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
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isUpdating ? null : _updateJournalEntry,
                icon: _isUpdating
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.check, size: 19),
                label: Text(
                  _isUpdating ? 'Updating...' : 'Update Journal Entry',
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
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

class _MapPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final minorRoadPaint = Paint()
      ..color = const Color(0xFFCAD8C7)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final greenPaint = Paint()
      ..color = const Color(0xFFC8DFC0);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFE2EEE7),
    );

    canvas.drawCircle(
      Offset(size.width * 0.13, size.height * 0.2),
      38,
      greenPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.8),
      48,
      greenPaint,
    );

    final road1 = Path()
      ..moveTo(-10, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.1,
        size.width + 10,
        size.height * 0.35,
      );

    final road2 = Path()
      ..moveTo(size.width * 0.3, -10)
      ..quadraticBezierTo(
        size.width * 0.6,
        size.height * 0.5,
        size.width * 0.75,
        size.height + 10,
      );

    final road3 = Path()
      ..moveTo(-10, size.height * 0.35)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.7,
        size.width + 10,
        size.height * 0.9,
      );

    canvas.drawPath(road1, minorRoadPaint);
    canvas.drawPath(road2, minorRoadPaint);
    canvas.drawPath(road3, roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
