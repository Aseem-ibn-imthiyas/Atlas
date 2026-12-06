
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/animated_navigation_bar.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  static const Color _navy = Color(0xFF173B4A);
  static const Color _teal = Color(0xFF087F70);
  static const Color _turquoise = Color(0xFF38C6C7);
  static const Color _background = Color(0xFFF7FCFC);
  static const Color _muted = Color(0xFF82949D);
  static const Color _lightBlue = Color(0xFFEAF6FD);

  final TextEditingController _searchController = TextEditingController();

  int _selectedFilter = 0;
  String _selectedTrip = 'Ella';

  final List<_JournalEntry> _entries = [
    _JournalEntry(
      date: '12 DEC 2026',
      trip: 'Ella Adventure · Day 1',
      title: 'Watching the Morning...',
      location: 'Demodara, Ella, Sri Lanka',
      description:
      'The morning started with fresh mountain air and the rhythmic chug of the train.',
      image: 'assets/images/Journal_Entry.png',
      photos: 3,
      synced: false,
    ),
    _JournalEntry(
      date: '08 NOV 2026',
      trip: 'Cultural Triangle Expedition · Day 2',
      title: 'Sunrise Climb to the Summit',
      location: 'Sigiriya, Central Province',
      description:
      'Breathtaking panoramic views after climbing 1,200 steps through the ancient landscape.',
      image: 'assets/images/Sigiriya.png',
      photos: 6,
      synced: true,
    ),
    _JournalEntry(
      date: '24 OCT 2026',
      trip: 'Southern Beaches Getaway · Day 3',
      title: 'Sunset Sailing & Secret Coral',
      location: 'Mirissa Bay, Southern Coast',
      description:
      'Spotted blue whales just 4 miles off the coast before anchoring in a peaceful bay.',
      image: 'assets/images/Galle_Fort.png',
      photos: 4,
      synced: true,
    ),
  ];

  List<_JournalEntry> get _filteredEntries {
    final query = _searchController.text.trim().toLowerCase();

    return _entries.where((entry) {
      final matchesSearch = query.isEmpty ||
          entry.title.toLowerCase().contains(query) ||
          entry.location.toLowerCase().contains(query) ||
          entry.trip.toLowerCase().contains(query);

      final matchesTrip = _selectedTrip == 'All' ||
          entry.trip.toLowerCase().contains(_selectedTrip.toLowerCase());

      return matchesSearch && matchesTrip;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCreateEntry() {
    context.push('/create-journal-entry');
  }

  void _openEntry(_JournalEntry entry) {
    context.push('/journal-entry-details');
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Memories',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Select Trip',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['All', 'Ella', 'Cultural Triangle', 'Southern Beaches']
                    .map((trip) {
                  final selected = _selectedTrip == trip;

                  return ChoiceChip(
                    label: Text(trip),
                    selected: selected,
                    selectedColor: _lightBlue,
                    onSelected: (_) {
                      setState(() => _selectedTrip = trip);
                      Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    final entries = _filteredEntries;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(35, 32, 35, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 42),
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
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'No memories found',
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

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Journals',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Recall Travel Memories',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF555555),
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
              child: Icon(Icons.add, color: Colors.white, size: 27),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR TRAVEL MEMORIES',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: _teal,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 17),
        Row(
          children: [
            _statCard(Icons.map_outlined, '12', 'Entries'),
            const SizedBox(width: 8),
            _statCard(Icons.explore_outlined, '5', 'Trips'),
            const SizedBox(width: 8),
            _statCard(Icons.camera_alt_outlined, '28', 'Photos'),
          ],
        ),
      ],
    );
  }

  Widget _statCard(IconData icon, String count, String label) {
    return Expanded(
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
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
              decoration: const BoxDecoration(
                color: _lightBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _teal, size: 19),
            ),
            const SizedBox(height: 3),
            Text(
              count,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF555555), size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search memories',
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
          InkWell(
            onTap: _showFilterOptions,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: _lightBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.tune,
                color: _navy,
                size: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        _filterTab('All Entries', 0, '12'),
        const SizedBox(width: 8),
        _filterTab('Recent', 1),
        const SizedBox(width: 8),
        Expanded(
          child: PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => _selectedTrip = value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'All', child: Text('All Trips')),
              PopupMenuItem(value: 'Ella', child: Text('Ella')),
              PopupMenuItem(
                value: 'Cultural Triangle',
                child: Text('Cultural Triangle'),
              ),
              PopupMenuItem(
                value: 'Southern Beaches',
                child: Text('Southern Beaches'),
              ),
            ],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    'By Trip: $_selectedTrip',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 17),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterTab(String label, int index, [String? count]) {
    final selected = _selectedFilter == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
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
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : const Color(0xFF333333),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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

  Widget _buildFeaturedMemory() {
    return GestureDetector(
      onTap: () => context.push('/journal-entry-details'),
      child: Container(
        height: 288,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          image: const DecorationImage(
            image: AssetImage('assets/images/Elle.png'),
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
                  _featuredTag('FEATURED MEMORY'),
                  const Spacer(),
                  _featuredTag('Ella Adventure'),
                ],
              ),
              const Spacer(),
              const Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      color: Colors.white70, size: 14),
                  SizedBox(width: 3),
                  Text(
                    'Ella, Sri Lanka  ·  12 Dec 2026',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              const Text(
                'A Beautiful Morning in Ella',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 19),
              Row(
                children: [
                  const Icon(Icons.camera_alt_outlined,
                      color: Colors.white70, size: 13),
                  const Text(
                    ' 3',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(width: 9),
                  const Icon(Icons.check_circle_outline,
                      color: _turquoise, size: 13),
                  const SizedBox(width: 3),
                  const Text(
                    'Synced',
                    style: TextStyle(color: _turquoise, fontSize: 11),
                  ),
                  const Spacer(),
                  const Text(
                    'View Memory',
                    style: TextStyle(
                      color: _turquoise,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(Icons.arrow_forward,
                      color: _turquoise, size: 15),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

  Widget _buildMemoriesHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Your Memories',
            style: TextStyle(
              color: _navy,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (_) {
            setState(() {
              _entries.setAll(0, _entries.reversed.toList());
            });
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'newest', child: Text('Newest first')),
            PopupMenuItem(value: 'oldest', child: Text('Oldest first')),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _lightBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Text(
                  'Sort: Newest first',
                  style: TextStyle(fontSize: 11, color: _navy),
                ),
                SizedBox(width: 4),
                Icon(Icons.sort, size: 14, color: _navy),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntryCard(_JournalEntry entry) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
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
                icon: const Icon(Icons.more_horiz, size: 19),
                onSelected: (value) {
                  if (value == 'edit') {
                    context.push('/edit-journal-entry');
                  } else if (value == 'delete') {
                    _confirmDelete(entry);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit Entry')),
                  PopupMenuItem(value: 'delete', child: Text('Delete Entry')),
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
                    Image.asset(
                      entry.image,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 96,
                        height: 96,
                        color: _lightBlue,
                        child: const Icon(Icons.photo, color: _teal),
                      ),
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
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: _teal),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            entry.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF555555),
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
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Color(0xFF555555),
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
                color: _teal,
                size: 14,
              ),
              const SizedBox(width: 5),
              Text(
                entry.synced ? 'Synced' : 'Saved locally',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF444444),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _openEntry(entry),
                child: const Row(
                  children: [
                    Text(
                      'Read Entry',
                      style: TextStyle(
                        color: Color(0xFF086B8A),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: Color(0xFF086B8A),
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

  Widget _smallTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: _lightBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Color(0xFF075B78),
        ),
      ),
    );
  }

  void _confirmDelete(_JournalEntry entry) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Memory?'),
        content: const Text(
          'Are you sure you want to delete this journal entry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _entries.remove(entry));
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Memory deleted')),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _JournalEntry {
  final String date;
  final String trip;
  final String title;
  final String location;
  final String description;
  final String image;
  final int photos;
  final bool synced;

  const _JournalEntry({
    required this.date,
    required this.trip,
    required this.title,
    required this.location,
    required this.description,
    required this.image,
    required this.photos,
    required this.synced,
  });
}
