import 'package:flutter/material.dart';
import '../DB/db.dart'; // Import DatabaseHelper

class BirthdaySelectionScreen extends StatefulWidget {
  const BirthdaySelectionScreen({super.key});

  @override
  State<BirthdaySelectionScreen> createState() =>
      _BirthdaySelectionScreenState();
}

class _BirthdaySelectionScreenState extends State<BirthdaySelectionScreen> {
  DateTime _selectedDate = DateTime(1995, 7, 11);
  int _selectedYear = 1995;
  int _selectedMonth = 7;
  int? _selectedDay = 11;
  int? _userId;
  Map<String, dynamic> _userData = {}; // Store all user data

  final List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
    ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      // Ensure id is always int
      _userId = int.tryParse(args['id'].toString());
      _userData = Map<String, dynamic>.from(args);
      _userData['id'] = _userId;
    }
  }

  Future<void> _saveBirthdayAndContinue() async {
    if (_userId == null || _selectedDay == null) return;

    final db = DatabaseHelper.instance;

    final selectedBirthday =
    DateTime(_selectedYear, _selectedMonth, _selectedDay!).toIso8601String();

    final existingPreferences = await db.getPreferencesByUserId(_userId!);
    if (existingPreferences == null) {
      await db.insertPreferences({
        'user_id': _userId!,
        'birthday': selectedBirthday,
      });
    } else {
      await db.updatePreferences(_userId!, {'birthday': selectedBirthday});
    }

    if (!mounted) return;
    _userData['birthday'] = selectedBirthday;

    Navigator.pushNamed(
      context,
      '/profile_photo_upload',
      arguments: _userData, // Pass full user data map
    );
  }

  void _skip() {
    if (_userId == null) return;
    Navigator.pushNamed(
      context,
      '/profile_photo_upload',
      arguments: _userData, // Pass full user data map
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Column(
          children: [
            // Header with skip
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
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
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Profile details',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Calendar container
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Birthday',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Year selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setState(() {
                              _selectedYear--;
                            });
                          },
                        ),
                        Text(
                          '$_selectedYear',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.pinkAccent,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setState(() {
                              _selectedYear++;
                            });
                          },
                        ),
                      ],
                    ),

                    // Month selector
                    DropdownButton<int>(
                      value: _selectedMonth,
                      items: List.generate(12, (index) {
                        return DropdownMenuItem(
                          value: index + 1,
                          child: Text(_months[index]),
                        );
                      }),
                      onChanged: (month) {
                        setState(() {
                          _selectedMonth = month!;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    // Calendar grid
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildCalendar(),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed:
                          _selectedDay != null ? _saveBirthdayAndContinue : null,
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

  Widget _buildCalendar() {
    int daysInMonth = DateTime(_selectedYear, _selectedMonth + 1, 0).day;
    int firstWeekday = DateTime(_selectedYear, _selectedMonth, 1).weekday;
    int adjustedFirstWeekday = firstWeekday == 7 ? 0 : firstWeekday;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
              .map(
                (day) => SizedBox(
              width: 40,
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
          )
              .toList(),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: adjustedFirstWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < adjustedFirstWeekday) return const SizedBox();

              int day = index - adjustedFirstWeekday + 1;
              bool isSelected = _selectedDay == day;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDay = day;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.pinkAccent : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 16,
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
