import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../DB/db.dart';

class ProfilePhotoUploadScreen extends StatefulWidget {
  const ProfilePhotoUploadScreen({super.key});

  @override
  State<ProfilePhotoUploadScreen> createState() =>
      _ProfilePhotoUploadScreenState();
}

class _ProfilePhotoUploadScreenState extends State<ProfilePhotoUploadScreen> {
  File? _selectedImage;
  Map<String, dynamic>? _userData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_userData == null) {
      _userData =
      ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _userData ??= {};
        _userData!['profile_photo_path'] = pickedFile.path;
      });
    }
  }

  Future<void> _savePhotoAndContinue() async {
    if (_userData == null) return;
    final db = DatabaseHelper.instance;

    // Safely parse userId from any type
    final userId = int.tryParse(_userData!['id'].toString());
    if (userId == null) return;

    // Update preferences with profile photo path
    final existingPreferences = await db.getPreferencesByUserId(userId);

    if (existingPreferences == null) {
      await db.insertPreferences({
        'user_id': userId,
        'profile_photo_path': _userData!['profile_photo_path'] ?? '',
      });
    } else {
      await db.updatePreferences(userId, {
        'profile_photo_path': _userData!['profile_photo_path'] ?? '',
      });
    }

    // Navigate to Interests Selection screen
    if (!mounted) return;
    Navigator.pushNamed(
      context,
      '/interests_selection',
      arguments: _userData,
    );
  }

  void _skipPhoto() {
    _userData ??= {};
    _userData!['profile_photo_path'] = '';
    _savePhotoAndContinue();
  }

  void _continue() {
    _savePhotoAndContinue();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Upload a Profile Photo',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 80,
                backgroundColor: Colors.grey.shade300,
                backgroundImage:
                _selectedImage != null ? FileImage(_selectedImage!) : null,
                child: _selectedImage == null
                    ? const Icon(
                  Icons.camera_alt,
                  size: 50,
                  color: Colors.white70,
                )
                    : null,
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: _skipPhoto,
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
    );
  }
}
