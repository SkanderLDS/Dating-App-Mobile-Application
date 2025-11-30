import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../DB/db.dart'; // Your DatabaseHelper

class InterestsSelectionScreen extends StatefulWidget {
  const InterestsSelectionScreen({super.key});

  @override
  State<InterestsSelectionScreen> createState() =>
      _InterestsSelectionScreenState();
}

class _InterestsSelectionScreenState extends State<InterestsSelectionScreen> {
  final List<String> _selectedInterests = [];
  Map<String, dynamic>? _userData;
  final int _maxInterests = 5;
  final int _minInterests = 2;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _interests = [
    {'name': 'Photography', 'icon': FontAwesomeIcons.camera},
    {'name': 'Shopping', 'icon': FontAwesomeIcons.bagShopping},
    {'name': 'Karaoke', 'icon': FontAwesomeIcons.microphone},
    {'name': 'Yoga', 'icon': FontAwesomeIcons.spa},
    {'name': 'Cooking', 'icon': FontAwesomeIcons.utensils},
    {'name': 'Tennis', 'icon': FontAwesomeIcons.tableTennisPaddleBall},
    {'name': 'Run', 'icon': FontAwesomeIcons.personRunning},
    {'name': 'Swimming', 'icon': FontAwesomeIcons.personSwimming},
    {'name': 'Art', 'icon': FontAwesomeIcons.paintbrush},
    {'name': 'Traveling', 'icon': FontAwesomeIcons.planeDeparture},
    {'name': 'Extreme', 'icon': FontAwesomeIcons.personSkiing},
    {'name': 'Music', 'icon': FontAwesomeIcons.music},
    {'name': 'Drink', 'icon': FontAwesomeIcons.wineGlass},
    {'name': 'Video games', 'icon': FontAwesomeIcons.gamepad},
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_userData == null) {
      _userData =
      ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    }
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        if (_selectedInterests.length < _maxInterests) {
          _selectedInterests.add(interest);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('You can select up to $_maxInterests interests'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }

  Future<void> _saveAndContinue({bool skipped = false}) async {
    if (_isSaving) return;
    _isSaving = true;

    if (!skipped && _selectedInterests.length < _minInterests) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least $_minInterests interests'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
      _isSaving = false;
      return;
    }

    if (_userData == null) {
      _isSaving = false;
      return;
    }

    final db = DatabaseHelper.instance;

    // Safely get userId
    final userId = int.tryParse(_userData!['id'].toString());
    if (userId == null) {
      _isSaving = false;
      return;
    }

    // Prepare preferences data
    final preferencesData = {
      'gender': _userData?['gender'] ?? '',
      'birthday': _userData?['birthday'] ?? '',
      'profile_photo_path': _userData?['profile_photo_path'] ?? '',
      'interests': skipped ? null : _selectedInterests.join(','),
      'bio': _userData?['bio'] ?? '',
      'location': _userData?['location'] ?? '',
    };

    // Insert or update preferences
    final existingPreferences = await db.getPreferencesByUserId(userId);
    if (existingPreferences == null) {
      await db.insertPreferences({'user_id': userId, ...preferencesData});
    } else {
      await db.updatePreferences(userId, preferencesData);
    }

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    _isSaving = false;
  }

  void _skip() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Skip Interests?'),
        content: const Text(
            'Adding interests helps us find better matches for you. Are you sure you want to skip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAndContinue(skipped: true);
            },
            child: const Text(
              'Skip',
              style: TextStyle(color: Colors.pinkAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String name, IconData icon, bool isSelected) {
    return GestureDetector(
      onTap: () => _toggleInterest(name),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.pinkAccent : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? Colors.pinkAccent : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.pinkAccent,
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 14,
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black54),
                    onPressed: () => Navigator.pop(context),
                  ),
                  TextButton(
                    onPressed: _skip,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: Colors.pinkAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                'Your interests',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                'Select a few of your interests and let everyone know what you are passionate about.',
                style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.4),
              ),
            ),
            const SizedBox(height: 30),

            // Interest chips
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  children: _interests.map((interest) {
                    final isSelected = _selectedInterests.contains(interest['name']);
                    return _buildInterestChip(
                        interest['name'], interest['icon'], isSelected);
                  }).toList(),
                ),
              ),
            ),

            // Counter + Continue button
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  Text(
                    '${_selectedInterests.length}/$_maxInterests selected',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _selectedInterests.isNotEmpty
                          ? () => _saveAndContinue()
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
