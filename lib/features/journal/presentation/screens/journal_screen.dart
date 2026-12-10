
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:atlas/shared/widgets/animated_navigation_bar.dart';
import 'package:atlas/core/services/journal_service.dart';
import 'package:atlas/app/theme/theme_provider.dart';
import 'package:atlas/l10n/app_localizations.dart';
import 'package:atlas/shared/widgets/connection_status_badge.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _muted = Color(0xFF82949D);
  static const Color _lightBlue = Color(0xFFEAF6FD);

  bool _isDark = false;

  Color get _background =>
      _isDark ? const Color(0xFF101C22) : const Color(0xFFF7FCFC);

  Color get _surface =>
      _isDark ? const Color(0xFF1B2A32) : Colors.white;

  Color get _primaryText =>
      _isDark ? const Color(0xFFF1F5F6) : _navy;

  Color get _secondaryText =>
      _isDark ? const Color(0xFFB0BEC5) : const Color(0xFF555555);

  Color get _border =>
      _isDark ? const Color(0xFF344750) : const Color(0xFFE6EFF3);

  Color get _softSurface =>
      _isDark ? const Color(0xFF243943) : _lightBlue;

  Color get _searchBackground =>
      _isDark ? const Color(0xFF1B2A32) : const Color(0xFFF7FCFC);

  final TextEditingController _searchController =
  TextEditingController();

  final JournalService _journalService = JournalService();

  int _selectedFilter = 0;
  String _selectedTrip = 'All';
  bool _isLoading = true;
  String? _loadError;
  bool _sortNewestFirst = true;

  List<_JournalEntry> _entries = [];

  AppLocalizations get _l10n =>
      AppLocalizations.of(context)!;

  int get _totalPhotos =>
      _entries.fold(0, (total, entry) => total + entry.photos);

  int get _totalTrips => _entries
      .map((entry) => entry.tripId)
      .where((id) => id.isNotEmpty)
      .toSet()
      .length;

  List<String> get _availableTrips => _entries
      .map((entry) => entry.trip)
      .where((trip) => trip.isNotEmpty)
      .toSet()
      .toList();

  List<_JournalEntry> get _sortedEntries {
    final entries = List<_JournalEntry>.from(_filteredEntries);

    entries.sort((a, b) {
      final comparison = a.journalDate.compareTo(b.journalDate);
      return _sortNewestFirst ? -comparison : comparison;
    });

    return entries;
  }

  List<_JournalEntry> get _filteredEntries {
    final query = _searchController.text.trim().toLowerCase();

    return _entries.where((entry) {
      final matchesSearch = query.isEmpty ||
          entry.title.toLowerCase().contains(query) ||
          entry.location.toLowerCase().contains(query) ||
          entry.trip.toLowerCase().contains(query);

      final matchesTrip =
          _selectedTrip == 'All' || entry.trip == _selectedTrip;

      return matchesSearch && matchesTrip;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadJournalEntries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // SCREEN SHELL
  // ============================================================

  Widget _screenShell({
    required Widget body,
    Widget? bottomNavigationBar,
  }) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: _background,
        statusBarIconBrightness:
        _isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness:
        _isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness:
        _isDark ? Brightness.light : Brightness.dark,
      ),
      child: Theme(
        data: ThemeData(
          brightness: _isDark ? Brightness.dark : Brightness.light,
          scaffoldBackgroundColor: _background,
          colorScheme: ColorScheme(
            brightness: _isDark ? Brightness.dark : Brightness.light,
            primary: _teal,
            onPrimary: Colors.white,
            secondary: _turquoise,
            onSecondary: _navy,
            error: Colors.red,
            onError: Colors.white,
            surface: _surface,
            onSurface: _primaryText,
          ),
        ),
        child: Scaffold(
          backgroundColor: _background,
          body: body,
          bottomNavigationBar: bottomNavigationBar,
        ),
      ),
    );
  }

  // ============================================================
  // JOURNAL DATA
  // ============================================================

  Future<void> _loadJournalEntries() async {
    try {
      final journalEntries =
      await _journalService.getJournalEntries();

      if (!mounted) return;

      setState(() {
        _entries = journalEntries
            .map((entry) => _JournalEntry.fromMap(
          entry,
          unknownTrip: _l10n.unknownTrip,
        ))
            .toList();

        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = _l10n.unableToLoadJournals;
      });
    }
  }

  Future<void> _deleteEntry(_JournalEntry entry) async {
    try {
      await _journalService.deleteJournalEntry(entry.id);

      if (!mounted) return;

      setState(() {
        _entries.removeWhere((item) => item.id == entry.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_l10n.journalEntryDeleted),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_l10n.unableToDeleteJournal),
        ),
      );
    }
  }

  // ============================================================
  // IMAGE HELPERS
  // ============================================================

  ImageProvider _getJournalImageProvider(String imagePath) {
    if (imagePath.isNotEmpty) {
      final file = File(imagePath);

      if (file.existsSync()) {
        return FileImage(file);
      }

      if (imagePath.startsWith('assets/')) {
        return AssetImage(imagePath);
      }
    }

    return const AssetImage('assets/images/Nuwareliya.png');
  }

  Widget _buildJournalImage({
    required String imagePath,
    required double width,
    required double height,
  }) {
    final File imageFile = File(imagePath);

    final ImageProvider imageProvider =
    imagePath.isNotEmpty && imageFile.existsSync()
        ? FileImage(imageFile)
        : AssetImage(
      imagePath.isNotEmpty
          ? imagePath
          : 'assets/images/Nuwareliya.png',
    );

    return Image(
      image: imageProvider,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: _softSurface,
          child: const Icon(
            Icons.photo,
            color: _teal,
          ),
        );
      },
    );
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _openCreateEntry() {
    context.push('/create-journal-entry');
  }

  void _openEntry(_JournalEntry entry) {
    context.push('/journal-entry-details/${entry.id}');
  }

  // ============================================================
  // FILTER OPTIONS
  // ============================================================

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _l10n.filterMemories,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _primaryText,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _l10n.selectTrip,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _primaryText,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', ..._availableTrips].map((trip) {
                  final selected = _selectedTrip == trip;

                  return ChoiceChip(
                    label: Text(
                      trip == 'All' ? _l10n.allTrips : trip,
                    ),
                    selected: selected,
                    selectedColor: _softSurface,
                    backgroundColor: _searchBackground,
                    labelStyle: TextStyle(
                      color: selected ? _teal : _primaryText,
                    ),
                    side: BorderSide(color: _border),
                    onSelected: (_) {
                      setState(() => _selectedTrip = trip);
                      Navigator.pop(sheetContext);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    _isDark = ref.watch(themeProvider);

    final entries = _sortedEntries;

    if (_isLoading) {
      return _screenShell(
        body: Center(
          child: CircularProgressIndicator(color: _teal),
        ),
      );
    }

    if (_loadError != null) {
      return _screenShell(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _l10n.unableToLoadJournals,
                style: TextStyle(color: _primaryText),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                  });
                  _loadJournalEntries();
                },
                child: Text(_l10n.tryAgain),
              ),
            ],
          ),
        ),
      );
    }

    return _screenShell(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(35, 32, 35, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 16),
                  const ConnectionStatusBadge(),
                  const SizedBox(height: 24),
                  _buildStatistics(),
                  const SizedBox(height: 48),
                  _buildSearchBar(),
                  const SizedBox(height: 20),
                  _buildFilters(),
                  const SizedBox(height: 20),
                  _buildFeaturedMemory(),
                  const SizedBox(height: 20),
                  _buildMemoriesHeader(),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
            if (entries.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    _l10n.noMemoriesFound,
                    style: TextStyle(color: _muted),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(35, 0, 35, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _buildEntryCard(entries[index]),
                      );
                    },
                    childCount: entries.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const AnimatedNavigationBar(
        selectedIndex: 3,
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _l10n.journals,
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  color: _primaryText,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _l10n.journalSubtitle,
                style: TextStyle(
                  fontSize: 15,
                  color: _secondaryText,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: _teal,
          shape: const CircleBorder(),
          elevation: 3,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _openCreateEntry,
            child: const SizedBox(
              width: 49,
              height: 49,
              child: Icon(
                Icons.add,
                color: Colors.white,
                size: 27,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STATISTICS
  // ============================================================

  Widget _buildStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.yourTravelMemories,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: _teal,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 17),
        Row(
          children: [
            _statCard(
              Icons.map_outlined,
              _entries.length.toString(),
              _l10n.journalEntryCount,
            ),
            const SizedBox(width: 8),
            _statCard(
              Icons.explore_outlined,
              _totalTrips.toString(),
              _l10n.journalTripCount,
            ),
            const SizedBox(width: 8),
            _statCard(
              Icons.camera_alt_outlined,
              _totalPhotos.toString(),
              _l10n.journalPhotoCount,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(
      IconData icon,
      String count,
      String label,
      ) {
    return Expanded(
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: _isDark ? 0.12 : 0.035,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _softSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: _isDark ? _turquoise : _teal,
                size: 19,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              count,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _primaryText,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: _secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: _searchBackground,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: _secondaryText,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                color: _primaryText,
                fontSize: 14,
              ),
              cursorColor: _teal,
              decoration: InputDecoration(
                hintText: _l10n.searchMemories,
                hintStyle: TextStyle(
                  color: _muted,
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
          InkWell(
            onTap: _showFilterOptions,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: _softSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.tune,
                color: _isDark ? _turquoise : _navy,
                size: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTERS
  // ============================================================

  Widget _buildFilters() {
    return Row(
      children: [
        _filterTab(
          _l10n.allEntries,
          0,
          _entries.length.toString(),
        ),
        const SizedBox(width: 8),
        _filterTab(_l10n.recent, 1),
        const SizedBox(width: 8),
        Expanded(
          child: PopupMenuButton<String>(
            color: _surface,
            onSelected: (value) {
              setState(() => _selectedTrip = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'All',
                child: Text(
                  _l10n.allTrips,
                  style: TextStyle(color: _primaryText),
                ),
              ),
              ..._availableTrips.map(
                    (trip) => PopupMenuItem(
                  value: trip,
                  child: Text(
                    trip,
                    style: TextStyle(color: _primaryText),
                  ),
                ),
              ),
            ],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    _l10n.filterByTrip(
                      _selectedTrip == 'All'
                          ? _l10n.allTrips
                          : _selectedTrip,
                    ),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: _primaryText,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 17,
                  color: _secondaryText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterTab(
      String label,
      int index, [
        String? count,
      ]) {
    final selected = _selectedFilter == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected ? _teal : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : _primaryText,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // FEATURED MEMORY
  // ============================================================

  Widget _buildFeaturedMemory() {
    if (_entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final entry = _entries.first;

    return GestureDetector(
      onTap: () => _openEntry(entry),
      child: Container(
        height: 288,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          image: DecorationImage(
            image: _getJournalImageProvider(entry.image),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.05),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.78),
              ],
              stops: const [0, 0.4, 1],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _featuredTag(_l10n.featuredMemory),
                  const Spacer(),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: _featuredTag(entry.trip),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.white70,
                    size: 14,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      '${entry.location}  ·  ${entry.date}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 19),
              Row(
                children: [
                  const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white70,
                    size: 13,
                  ),
                  Text(
                    ' ${entry.photos}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 9),
                  const Icon(
                    Icons.check_circle_outline,
                    color: _turquoise,
                    size: 13,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _l10n.synced,
                    style: const TextStyle(
                      color: _turquoise,
                      fontSize: 11,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _l10n.viewMemory,
                    style: const TextStyle(
                      color: _turquoise,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward,
                    color: _turquoise,
                    size: 15,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featuredTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ============================================================
  // MEMORIES HEADER AND SORTING
  // ============================================================

  Widget _buildMemoriesHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _l10n.yourMemories,
            style: TextStyle(
              color: _primaryText,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        PopupMenuButton<String>(
          color: _surface,
          onSelected: (value) {
            setState(() {
              _sortNewestFirst = value == 'newest';
            });
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'newest',
              child: Text(
                _l10n.newestFirst,
                style: TextStyle(color: _primaryText),
              ),
            ),
            PopupMenuItem(
              value: 'oldest',
              child: Text(
                _l10n.oldestFirst,
                style: TextStyle(color: _primaryText),
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: _softSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  '${_l10n.sort}: '
                      '${_sortNewestFirst ? _l10n.newest : _l10n.oldest} '
                      '${_l10n.first}',
                  style: TextStyle(
                    fontSize: 11,
                    color: _isDark ? _turquoise : _navy,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.sort,
                  size: 14,
                  color: _isDark ? _turquoise : _navy,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // JOURNAL ENTRY CARD
  // ============================================================

  Widget _buildEntryCard(_JournalEntry entry) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: _isDark ? 0.12 : 0.035,
            ),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _smallTag(entry.date),
              const Spacer(),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_horiz,
                  size: 19,
                  color: _secondaryText,
                ),
                color: _surface,
                onSelected: (value) {
                  if (value == 'edit') {
                    context.push('/edit-journal-entry/${entry.id}');
                  } else if (value == 'delete') {
                    _confirmDelete(entry);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(
                      _l10n.editEntry,
                      style: TextStyle(color: _primaryText),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      _l10n.deleteEntry,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 1),
          _smallTag(entry.trip),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Stack(
                  children: [
                    _buildJournalImage(
                      imagePath: entry.image,
                      width: 96,
                      height: 96,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xCC333333),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.camera_alt_outlined,
                              size: 11,
                              color: Colors.white,
                            ),
                            Text(
                              ' ${entry.photos}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: _teal,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            entry.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: _secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: _secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(
                entry.synced
                    ? Icons.cloud_done_outlined
                    : Icons.offline_pin_outlined,
                color: _isDark ? _turquoise : _teal,
                size: 14,
              ),
              const SizedBox(width: 5),
              Text(
                entry.synced
                    ? _l10n.synced
                    : _l10n.savedLocally,
                style: TextStyle(
                  fontSize: 11,
                  color: _secondaryText,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _openEntry(entry),
                child: Row(
                  children: [
                    Text(
                      _l10n.readEntry,
                      style: const TextStyle(
                        color: Color(0xFF38C6C7),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: Color(0xFF38C6C7),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SMALL TAG
  // ============================================================

  Widget _smallTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _softSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _isDark ? _turquoise : const Color(0xFF075B78),
        ),
      ),
    );
  }

  // ============================================================
  // DELETE CONFIRMATION
  // ============================================================

  void _confirmDelete(_JournalEntry entry) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          backgroundColor: _surface,
          title: Text(
            l10n.deleteMemoryTitle,
            style: TextStyle(color: _primaryText),
          ),
          content: Text(
            l10n.deleteMemoryConfirmation,
            style: TextStyle(color: _secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                l10n.cancel,
                style: TextStyle(color: _secondaryText),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _deleteEntry(entry);
              },
              child: Text(
                l10n.delete,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================
// JOURNAL ENTRY MODEL
// ============================================================

class _JournalEntry {
  final String id;
  final String tripId;
  final String date;
  final String trip;
  final String title;
  final String location;
  final String description;
  final String image;
  final int photos;
  final bool synced;
  final DateTime journalDate;

  const _JournalEntry({
    required this.id,
    required this.tripId,
    required this.date,
    required this.trip,
    required this.title,
    required this.location,
    required this.description,
    required this.image,
    required this.photos,
    required this.synced,
    required this.journalDate,
  });

  factory _JournalEntry.fromMap(
      Map<String, dynamic> data, {
        String unknownTrip = 'Unknown Trip',
      }) {
    final rawDate = data['journalDate'];

    final DateTime journalDate = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.tryParse(rawDate?.toString() ?? '') ??
        DateTime.now();

    final coverImage = data['coverImage']?.toString() ?? '';

    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    return _JournalEntry(
      id: data['id']?.toString() ?? '',
      tripId: data['tripId']?.toString() ?? '',
      date:
      '${journalDate.day.toString().padLeft(2, '0')} '
          '${months[journalDate.month - 1]} '
          '${journalDate.year}',
      trip: data['tripName']?.toString() ?? unknownTrip,
      title: data['title']?.toString() ?? '',
      location: data['location']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      image: coverImage,
      photos: coverImage.isNotEmpty ? 1 : 0,
      synced: true,
      journalDate: journalDate,
    );
  }
}
