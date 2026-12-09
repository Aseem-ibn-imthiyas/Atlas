
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:atlas/core/services/journal_service.dart';
import 'package:atlas/core/services/trip_service.dart';

class ViewJournalEntryScreen extends StatefulWidget {
  final String journalId;

  const ViewJournalEntryScreen({
    super.key,
    required this.journalId,
  });

  @override
  State<ViewJournalEntryScreen> createState() =>
      _ViewJournalEntryScreenState();
}

class _ViewJournalEntryScreenState extends State<ViewJournalEntryScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF38C6C7);

  final JournalService _journalService = JournalService();
  final TripService _tripService = TripService();

  bool _isLoading = true;
  String? _loadError;

  Map<String, dynamic>? _journal;
  Map<String, dynamic>? _linkedTrip;

  List<String> _tags = [];

  String _weekdayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[weekday - 1];
  }

  String _monthName(int month) {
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

    return months[month - 1];
  }

  @override
  void initState() {
    super.initState();
    _loadJournalEntry();
  }

  Future<void> _loadJournalEntry() async {
    try {
      final journal = await _journalService.getJournalEntry(
        widget.journalId,
      );

      if (journal == null) {
        throw Exception('Journal entry not found.');
      }

      final tripId = journal['tripId']?.toString();

      Map<String, dynamic>? linkedTrip;

      if (tripId != null && tripId.isNotEmpty) {
        final trips = await _tripService.getTrips();

        for (final trip in trips) {
          if (trip['id'] == tripId) {
            linkedTrip = trip;
            break;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _journal = journal;
        _linkedTrip = linkedTrip;
        _tags = List<String>.from(journal['tags'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadError = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openLinkedTrip() {
    final tripId = _linkedTrip?['id']?.toString();

    if (tripId == null || tripId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Linked trip is unavailable.'),
        ),
      );
      return;
    }

    context.push('/trip-details', extra: tripId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(color: _teal),
        )
            : _loadError != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Text(
              'Unable to load journal entry.\n$_loadError',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _navy),
            ),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(35, 20, 35, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 34),
              _buildCoverImage(),
              const SizedBox(height: 30),
              _buildJournalInformation(),
              const SizedBox(height: 18),
              _buildLinkedTrip(),
              const SizedBox(height: 45),
              _buildTravelStory(),
              const SizedBox(height: 25),
              _buildTags(),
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
              'View Journal',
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
          'View captured moment from your journey.',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildCoverImage() {
    final coverImage = _journal?['coverImage']?.toString() ?? '';

    ImageProvider backgroundImage;

    if (coverImage.isEmpty) {
      backgroundImage = const AssetImage('assets/images/Nuwareliya.png');
    } else if (coverImage.startsWith('assets/')) {
      backgroundImage = AssetImage(coverImage);
    } else {
      backgroundImage = File(coverImage).existsSync()
          ? FileImage(File(coverImage))
          : const AssetImage('assets/images/Nuwareliya.png');
    }

    final location = _journal?['location']?.toString().trim() ?? '';

    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        image: DecorationImage(
          image: backgroundImage,
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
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
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            const Text(
              'TRAVEL JOURNAL',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    location.isNotEmpty ? location : 'Travel Memory',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.40),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.cloud_outlined,
                        color: _turquoise,
                        size: 14,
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
          ],
        ),
      ),
    );
  }

  Widget _buildJournalInformation() {
    final journal = _journal ?? {};

    final title = journal['title']?.toString() ?? 'Untitled Journal';

    final journalDate = journal['journalDate'] is Timestamp
        ? (journal['journalDate'] as Timestamp).toDate()
        : DateTime.now();

    final formattedDate =
        '${_weekdayName(journalDate.weekday)}, '
        '${journalDate.day} ${_monthName(journalDate.month)} '
        '${journalDate.year}';

    final location = journal['location']?.toString().trim() ?? '';

    final tags = List<String>.from(journal['tags'] ?? []);
    final category = tags.isNotEmpty ? tags.first.toUpperCase() : 'TRAVEL DIARY';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF79E8D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              const Text(
                '•  Private Journal',
                style: TextStyle(
                  color: Color(0xFF555555),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 28,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 17),
          _informationRow(
            Icons.calendar_today_outlined,
            formattedDate,
          ),
          if (location.isNotEmpty) ...[
            const SizedBox(height: 9),
            _informationRow(
              Icons.location_on_outlined,
              location,
            ),
          ],
        ],
      ),
    );
  }

  Widget _informationRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: _teal, size: 17),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: _navy,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLinkedTrip() {
    final trip = _linkedTrip;

    if (trip == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'LINKED TRIP',
              style: TextStyle(
                color: Color(0xFF555555),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'No linked trip available.',
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ),
        ],
      );
    }

    final tripName = trip['tripName']?.toString() ?? 'Untitled Trip';

    final startDate = trip['startDate'] is Timestamp
        ? (trip['startDate'] as Timestamp).toDate()
        : DateTime.tryParse(trip['startDate']?.toString() ?? '');

    final endDate = trip['endDate'] is Timestamp
        ? (trip['endDate'] as Timestamp).toDate()
        : DateTime.tryParse(trip['endDate']?.toString() ?? '');

    String dateRange = 'Dates not available';

    if (startDate != null && endDate != null) {
      dateRange =
      '${startDate.day} ${_monthName(startDate.month).substring(0, 3)}'
          ' – ${endDate.day} ${_monthName(endDate.month).substring(0, 3)}'
          ' ${endDate.year}';
    }

    final coverImage = trip['coverImage']?.toString() ?? '';

    ImageProvider tripImage;

    if (coverImage.isEmpty) {
      tripImage = const AssetImage('assets/images/Nuwaraeliya.png');
    } else if (coverImage.startsWith('assets/')) {
      tripImage = AssetImage(coverImage);
    } else {
      tripImage = File(coverImage).existsSync()
          ? FileImage(File(coverImage))
          : const AssetImage('assets/images/Nuwaraeliya.png');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text(
            'LINKED TRIP',
            style: TextStyle(
              color: Color(0xFF555555),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image(
                  image: tripImage,
                  width: 51,
                  height: 51,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tripName,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      dateRange,
                      style: const TextStyle(
                        color: Color(0xFF666666),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _openLinkedTrip,
                child: const Row(
                  children: [
                    Text(
                      'View Trip',
                      style: TextStyle(
                        color: Color(0xFF086B8A),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: Color(0xFF086B8A),
                      size: 15,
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

  Widget _buildTravelStory() {
    final description =
        _journal?['description']?.toString().trim() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(17, 20, 17, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.menu_book_outlined,
                color: _teal,
                size: 22,
              ),
              SizedBox(width: 9),
              Text(
                'My Travel Story',
                style: TextStyle(
                  color: _navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description.isNotEmpty
                ? description
                : 'No travel story added yet.',
            style: const TextStyle(
              color: _navy,
              fontSize: 14,
              height: 1.58,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTags() {
    if (_tags.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TAGS',
          style: TextStyle(
            color: Color(0xFF555555),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: _tags.map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFB7F4E9),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check,
                    color: _teal,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tag,
                    style: const TextStyle(
                      color: _teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PhotoViewerScreen extends StatefulWidget {
  final List<String> photos;
  final int initialIndex;

  const _PhotoViewerScreen({
    required this.photos,
    required this.initialIndex,
  });

  @override
  State<_PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<_PhotoViewerScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.photos.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: Image.asset(
                      widget.photos[index],
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 12,
              left: 15,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 27,
                ),
              ),
            ),
            Positioned(
              top: 23,
              right: 22,
              child: Text(
                '${_currentIndex + 1} / ${widget.photos.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
