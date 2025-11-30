import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import '../DB/db.dart';
import '../models/user_model.dart';
import '../models/preference_model.dart';

class ProfileDetailsReviewScreen extends StatefulWidget {
  const ProfileDetailsReviewScreen({super.key});

  @override
  State<ProfileDetailsReviewScreen> createState() =>
      _ProfileDetailsReviewScreenState();
}

class _ProfileDetailsReviewScreenState extends State<ProfileDetailsReviewScreen> {
  Map<String, dynamic>? _userData;
  final ImagePicker _picker = ImagePicker();
  File? _updatedImage;
  bool _isSaving = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  String? _selectedGender;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_userData == null) {
      final args =
      ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (args != null) {
        final user = args['user'] ?? {};
        final prefs = args['preferences'] ?? {};

        _userData = {
          'full_name': user['full_name'] ?? args['full_name'] ?? 'Not set',
          'email': user['email'] ?? args['email'] ?? 'Not set',
          'gender': prefs['gender'] ?? args['gender'] ?? 'Not set',
          'birthday': prefs['birthday'] ?? args['birthday'] ?? 'Not set',
          'profile_photo_path':
          prefs['profile_photo_path'] ?? args['profile_photo_path'] ?? '',
        };

        _nameController.text = _userData!['full_name'];
        _emailController.text = _userData!['email'];

        // ✅ Pre-fill dropdown only if gender exists and is valid
        final genderValue = _userData!['gender'];
        if (genderValue != null &&
            genderValue.toString().isNotEmpty &&
            genderValue != 'Not set') {
          _selectedGender = genderValue.toString();
        }

        debugPrint('📩 Loaded (flattened) user data: $_userData');
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading:
                  const Icon(Icons.photo_library, color: Colors.pinkAccent),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading:
                  const Icon(Icons.camera_alt, color: Colors.pinkAccent),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _updatedImage = File(image.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _saveImageToAppDirectory(File imageFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final profileImagesDir = Directory('${appDir.path}/DB/profile_images');

      if (!await profileImagesDir.exists()) {
        await profileImagesDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'profile_$timestamp$extension';
      final savedImagePath = '${profileImagesDir.path}/$fileName';

      final savedImage = await imageFile.copy(savedImagePath);
      return savedImage.path;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }

  String _formatBirthday(String? birthday) {
    if (birthday == null || birthday.isEmpty) return 'Not set';
    try {
      final date = DateTime.parse(birthday);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return birthday;
    }
  }

  Future<void> _confirmAndSave() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      String? finalPhotoPath = _userData?['profile_photo_path'];

      if (_updatedImage != null) {
        finalPhotoPath = await _saveImageToAppDirectory(_updatedImage!);
      }

      _userData!['full_name'] = _nameController.text.trim();
      _userData!['email'] = _emailController.text.trim();
      _userData!['gender'] = _selectedGender ?? 'Not set';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('full_name', _userData!['full_name']);
      await prefs.setString('email', _userData!['email']);
      await prefs.setString('birthday', _userData?['birthday'] ?? '');
      await prefs.setString('gender', _userData?['gender'] ?? 'Not set');
      if (finalPhotoPath != null) {
        await prefs.setString('profile_photo_path', finalPhotoPath);
      }

      // ✅ Update in SQLite DB
      final dbHelper = DatabaseHelper.instance;
      final user = await dbHelper.getUserByEmail(_userData!['email']);
      if (user != null) {
        final userId = user['id'] as int;

        await dbHelper.updateUser(userId, {
          'full_name': _userData!['full_name'],
          'email': _userData!['email'],
        });

        await dbHelper.updatePreferences(userId, {
          'gender': _userData!['gender'],
          'birthday': _userData?['birthday'] ?? '',
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _skipAndSave() => _confirmAndSave();

  @override
  Widget build(BuildContext context) {
    final fullName = _userData?['full_name'] ?? 'Not set';
    final email = _userData?['email'] ?? 'Not set';
    final birthday = _formatBirthday(_userData?['birthday']);

    debugPrint('🧩 Display gender: $_selectedGender');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon:
                    const Icon(Icons.arrow_back_ios, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                  TextButton(
                    onPressed: _isSaving ? null : _skipAndSave,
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      'Profile details',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.shade200,
                              image: _getProfileImage(),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _changePhoto,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: Colors.pinkAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildField('Full name', fullName),
                    _buildField('Email', email),
                    _buildGenderDropdown(),
                    _buildField('Birthday', birthday),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _confirmAndSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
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
                    'Confirm',
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.pink.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: const TextStyle(
                fontSize: 15,
                color: Colors.pinkAccent,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _buildGenderDropdown() => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gender',
            style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.pink.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedGender,
              hint: const Text('Select Gender', style: TextStyle(color: Colors.pinkAccent)),
              items: ['Male', 'Female', 'Other'].map((gender) {
                return DropdownMenuItem<String>(
                  value: gender,
                  child: Text(gender, style: const TextStyle(color: Colors.pinkAccent)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGender = value;
                  _userData!['gender'] = value;
                });
              },
            ),
          ),
        ),
      ],
    ),
  );

  DecorationImage? _getProfileImage() {
    if (_updatedImage != null) {
      return DecorationImage(image: FileImage(_updatedImage!), fit: BoxFit.cover);
    }
    final photoPath = _userData?['profile_photo_path'];
    if (photoPath != null && photoPath.toString().isNotEmpty) {
      final file = File(photoPath);
      if (file.existsSync()) {
        return DecorationImage(image: FileImage(file), fit: BoxFit.cover);
      }
    }
    return null;
  }
}
