import 'package:flutter/material.dart';
import '../DB/db.dart'; // Import your DatabaseHelper

class GenderSelectionScreen extends StatefulWidget {
  const GenderSelectionScreen({super.key});

  @override
  State<GenderSelectionScreen> createState() => _GenderSelectionScreenState();
}

class _GenderSelectionScreenState extends State<GenderSelectionScreen> {
  String? _selectedGender;
  int? _userId; // Store the userId directly

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get userId passed from previous screen
    final args =
    ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _userId == null) {
      _userId = args['id'] as int?;
    }
  }

  Future<void> _saveGenderAndContinue() async {
    if (_userId == null) return;

    final db = DatabaseHelper.instance;

    // Insert or update preferences
    final existingPreferences = await db.getPreferencesByUserId(_userId!);
    if (existingPreferences == null) {
      await db.insertPreferences({
        'user_id': _userId!,
        'gender': _selectedGender ?? '',
      });
    } else {
      await db.updatePreferences(_userId!, {
        'gender': _selectedGender ?? '',
      });
    }

    // Navigate to next screen
    if (!mounted) return;
    Navigator.pushNamed(context, '/birthday_selection', arguments: {
      'id': _userId,
    });
  }

  void _skip() {
    if (_userId == null) return;
    Navigator.pushNamed(context, '/birthday_selection', arguments: {
      'id': _userId,
    });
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
              padding: const EdgeInsets.all(16.0),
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

            // Main content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    const Text(
                      'I am a',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 40),

                    _buildGenderOption(
                      label: 'Woman',
                      value: 'woman',
                      isSelected: _selectedGender == 'woman',
                      onTap: () => setState(() => _selectedGender = 'woman'),
                    ),
                    const SizedBox(height: 15),
                    _buildGenderOption(
                      label: 'Man',
                      value: 'man',
                      isSelected: _selectedGender == 'man',
                      onTap: () => setState(() => _selectedGender = 'man'),
                    ),
                    const SizedBox(height: 15),
                    GestureDetector(
                      onTap: _showOtherGenderDialog,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Choose another',
                              style:
                              TextStyle(fontSize: 16, color: Colors.black87),
                            ),
                            Icon(Icons.arrow_forward_ios,
                                size: 16, color: Colors.grey.shade400),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _selectedGender != null
                              ? _saveGenderAndContinue
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            disabledBackgroundColor: Colors.grey.shade300,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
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
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption({
    required String label,
    required String value,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.pinkAccent : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.pinkAccent : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check,
                color: Colors.white,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _showOtherGenderDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choose your gender'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Non-binary'),
                onTap: () {
                  setState(() => _selectedGender = 'non-binary');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Prefer not to say'),
                onTap: () {
                  setState(() => _selectedGender = 'prefer-not-to-say');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Other'),
                onTap: () {
                  setState(() => _selectedGender = 'other');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
