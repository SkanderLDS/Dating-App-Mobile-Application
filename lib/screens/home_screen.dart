import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../DB/db.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
    }
  }

  int _selectedIndex = 1; // Middle tab (heart) selected

  final List<Map<String, String>> profiles = [
    {
      'name': 'Jessica Parker',
      'age': '23',
      'profession': 'Professional model',
      'distance': '1 km',
      'image':
      'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=600'
    },
    {
      'name': 'Ava Smith',
      'age': '25',
      'profession': 'UX Designer',
      'distance': '3 km',
      'image':
      'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg?auto=compress&cs=tinysrgb&w=600'
    },
    {
      'name': 'Lara Johnson',
      'age': '22',
      'profession': 'Photographer',
      'distance': '2 km',
      'image':
      'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg?auto=compress&cs=tinysrgb&w=600'
    },
  ];

  /// ✅ Fetch user and preference data from DB correctly
  Future<Map<String, dynamic>> _getCurrentUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id'); // ✅ use the correct key
    if (userId == null) return {};

    final dbHelper = DatabaseHelper.instance;
    final db = await dbHelper.database;

    // Query user table
    final userResult =
    await db.query('users', where: 'id = ?', whereArgs: [userId]);
    final user = userResult.isNotEmpty ? userResult.first : {};

    // Query preferences table
    final prefResult =
    await db.query('preferences', where: 'user_id = ?', whereArgs: [userId]);
    final prefData = prefResult.isNotEmpty ? prefResult.first : {};

    // Flatten and match keys expected by ProfileDetailsReviewScreen
    return {
      'full_name': user['full_name'] ?? '',
      'email': user['email'] ?? '',
      'birthday': prefData['birthday'] ?? '',
      'gender': prefData['gender'] ?? '',
      'profile_photo_path': prefData['profile_photo_path'] ?? '',
    };
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Column(
          children: [
            Text(
              'Discover',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Chicago, IL',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: PageView.builder(
          itemCount: profiles.length,
          controller: PageController(viewportFraction: 0.9),
          itemBuilder: (context, index) {
            final profile = profiles[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      profile['image']!,
                      height: double.infinity,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 15,
                    left: 15,
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 5),
                          Text(
                            profile['distance']!,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${profile['name']}, ${profile['age']}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile['profession']!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        color: Colors.white,
        elevation: 10,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  Icons.person_outline,
                  color: _selectedIndex == 0 ? Colors.pinkAccent : Colors.grey,
                ),
                onPressed: () async {
                  setState(() => _selectedIndex = 0);

                  // ✅ Fetch the user data from DB using the correct key
                  final userData = await _getCurrentUserData();

                  if (context.mounted) {
                    Navigator.pushNamed(
                      context,
                      '/profile_details_review',
                      arguments: userData,
                    );
                  }
                },
              ),
              IconButton(
                icon: Icon(Icons.favorite,
                    color: _selectedIndex == 1
                        ? Colors.pinkAccent
                        : Colors.grey),
                onPressed: () {
                  setState(() => _selectedIndex = 1);
                },
              ),
              IconButton(
                icon: Icon(Icons.chat_bubble_outline,
                    color: _selectedIndex == 2
                        ? Colors.pinkAccent
                        : Colors.grey),
                onPressed: () {
                  setState(() => _selectedIndex = 2);
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.grey),
                onPressed: () => _logout(context),
              ),
            ],
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.pinkAccent,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.favorite, color: Colors.white, size: 30),
      ),
    );
  }
}
