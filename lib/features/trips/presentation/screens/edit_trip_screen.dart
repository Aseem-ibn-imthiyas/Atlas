
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:atlas/features/create_trip/presentation/screens/create_trip_screen.dart';

// -----------------------------------------------------------------------------
// EDIT TRIP SCREEN
// -----------------------------------------------------------------------------

class EditTripScreen extends StatefulWidget {
  const EditTripScreen({super.key});

  @override
  State<EditTripScreen> createState() => _EditTripScreenState();
}

class _EditTripScreenState extends State<EditTripScreen> {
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

  final String _selectedDestination = 'Ella';

  String _selectedTripType = 'Adventure';
  String _selectedTraveller = 'Partner';

  String _coverImagePath = 'assets/images/Elle.png';

  bool _isSaving = false;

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

  void _changeCoverImage() {
    _showMessage('Image selection coming soon.');
  }

  void _deleteCoverImage() {
    setState(() {
      _coverImagePath = 'assets/images/Elle.png';
    });

    _showMessage('Cover image reset.');
  }

  void _changeDestination() {
    _showMessage('Destination selection coming soon.');
  }

  void _discardChanges() {
    context.pop();
  }

  Future<void> _saveChanges() async {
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
      'Changes saved: $_selectedTripType trip with $_selectedTraveller.',
    );
  }

  Widget _buildDescriptionField() {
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
          controller: _descriptionController,
          minLines: 3,
          maxLines: 4,
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Describe your trip...',
            hintStyle: const TextStyle(
              fontSize: 12,
              color: Color(0xFF9AA9AE),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            counterStyle: const TextStyle(
              fontSize: 10,
              color: Color(0xFF82949D),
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
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCFC),
      body: SafeArea(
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
                        'Edit Trip',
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
                    'Edit your next adventure',
                    style: TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Cover Photo
              EditTripCoverPhoto(
                imagePath: _coverImagePath,
                onChangeImage: _changeCoverImage,
                onDeleteImage: _deleteCoverImage,
              ),

              const SizedBox(height: 29),

              // Trip Name
              TripNameField(
                controller: _tripNameController,
              ),

              const SizedBox(height: 29),

              // Destination
              SelectedDestinationCard(
                destination: _selectedDestination,
                onChange: _changeDestination,
                onChooseDifferent: _changeDestination,
              ),

              const SizedBox(height: 29),

              // Travel Dates
              const TravelDatePicker(),

              const SizedBox(height: 29),

              // Trip Description
              _buildDescriptionField(),

              const SizedBox(height: 29),

              // Trip Type
              TripTypeSelector(
                onChanged: (value) {
                  setState(() {
                    _selectedTripType = value;
                  });
                },
              ),

              const SizedBox(height: 29),

              // Travelling With
              TravellingWithSelector(
                onChanged: (value) {
                  setState(() {
                    _selectedTraveller = value;
                  });
                },
              ),

              const SizedBox(height: 29),

              // Additional Notes
              AdditionalNotesField(
                controller: _notesController,
              ),

              const SizedBox(height: 24),

              // Bottom Actions - Inside Scroll Area
              EditTripBottomBar(
                isSaving: _isSaving,
                onDiscard: _discardChanges,
                onSaveChanges: _saveChanges,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// EDIT TRIP COVER PHOTO
// -----------------------------------------------------------------------------

class EditTripCoverPhoto extends StatelessWidget {
  final String imagePath;
  final VoidCallback? onChangeImage;
  final VoidCallback? onDeleteImage;

  const EditTripCoverPhoto({
    super.key,
    required this.imagePath,
    this.onChangeImage,
    this.onDeleteImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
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
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.25),
                  ],
                ),
              ),
            ),
          ),

          // Change Cover Image
          Positioned(
            left: 12,
            bottom: 12,
            child: ElevatedButton.icon(
              onPressed: onChangeImage ??
                      () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Image selection coming soon'),
                      ),
                    );
                  },
              icon: const Icon(
                Icons.camera_alt_outlined,
                size: 16,
              ),
              label: const Text('Change Cover Image'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF173B4A),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Delete Cover Image
          Positioned(
            right: 12,
            bottom: 12,
            child: Material(
              color: Colors.white.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onDeleteImage ??
                        () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Cover image deleted'),
                        ),
                      );
                    },
                child: const SizedBox(
                  width: 39,
                  height: 39,
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFF173B4A),
                    size: 20,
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

// -----------------------------------------------------------------------------
// EDIT TRIP BOTTOM BAR
// -----------------------------------------------------------------------------

class EditTripBottomBar extends StatelessWidget {
  final VoidCallback onDiscard;
  final VoidCallback onSaveChanges;
  final bool isSaving;

  const EditTripBottomBar({
    super.key,
    required this.onDiscard,
    required this.onSaveChanges,
    this.isSaving = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FCFC),
        borderRadius: BorderRadius.circular(18),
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
            child: OutlinedButton(
              onPressed: isSaving ? null : onDiscard,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF173B4A),
                side: BorderSide.none,
                minimumSize: const Size(0, 52),
                shape: const StadiumBorder(),
                elevation: 1,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Discard'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : onSaveChanges,
              icon: Icon(
                isSaving ? Icons.hourglass_top : Icons.check_rounded,
                size: 19,
              ),
              label: Text(
                isSaving ? 'Saving...' : 'Save Changes',
              ),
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
