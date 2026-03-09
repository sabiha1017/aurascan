// ignore_for_file: use_super_parameters, deprecated_member_use, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_screen.dart'; // ✅ HomeScreen import

// ✅ Shared Logo AppBar Title
Widget _buildLogoTitle() {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: ClipOval(
          child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
        ),
      ),
      const SizedBox(width: 10),
      const Text(
        'AuraScan',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    ],
  );
}

class EducationScreen extends StatefulWidget {
  const EducationScreen({Key? key}) : super(key: key);

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _primaryColor,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // ✅ Back Arrow - HomeScreen కి navigate చేస్తుంది
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(
                  name: '',
                  email: '',
                  package: '',
                ),
              ),
              (route) => false,
            );
          },
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryColor, _secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        title: _buildLogoTitle(),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: _buildVerticalEducationCard(
                  context,
                  title: 'Entire Day\nSchedule',
                  icon: Icons.calendar_today_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DayScheduleDetailScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildVerticalEducationCard(
                  context,
                  title: 'Healthy\nHabits',
                  icon: Icons.favorite_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HealthyHabitsDetailScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildVerticalEducationCard(
                  context,
                  title: "Do's &\nDon'ts",
                  icon: Icons.rule_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DosAndDontsDetailScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalEducationCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, _primaryColor.withOpacity(0.08)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _primaryColor.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: _primaryColor.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _primaryColor.withOpacity(0.2),
                    _primaryColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _primaryColor.withOpacity(0.3), width: 1.5),
              ),
              child: Icon(icon, color: _primaryColor, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================
// 1. ENTIRE DAY SCHEDULE DETAIL SCREEN
// ========================================
class DayScheduleDetailScreen extends StatelessWidget {
  const DayScheduleDetailScreen({Key? key}) : super(key: key);

  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // ✅ Back Arrow - EducationScreen కి తిరిగి వెళ్తుంది
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryColor, _secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        title: _buildLogoTitle(),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB967FF), Color(0xFF9F5BFF)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB967FF).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildScheduleIcon(Icons.self_improvement, 'Morning'),
                      _buildScheduleIcon(Icons.fitness_center, 'Exercise'),
                      _buildScheduleIcon(Icons.restaurant, 'Meals'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildScheduleIcon(Icons.directions_bike, 'Activity'),
                      _buildScheduleIcon(Icons.access_time, 'Schedule'),
                      _buildScheduleIcon(Icons.bedtime, 'Sleep'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildScheduleIcon(Icons.book, 'Reading'),
                      _buildScheduleIcon(Icons.groups, 'Social'),
                      _buildScheduleIcon(Icons.shopping_cart, 'Shopping'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'ENTIRE DAY SCHEDULE',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 4,
              width: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFB967FF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Aurascan offers a full-day schedule with:',
              style: TextStyle(
                fontSize: 17,
                color: Color(0xFF2D3142),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            _buildScheduleItem('Morning', 'Meditation, breathing, and light exercise',
                Icons.wb_sunny_rounded, const Color(0xFFB967FF)),
            const SizedBox(height: 16),
            _buildScheduleItem('Afternoon', 'Exercise, mental wellness activities, or therapy',
                Icons.fitness_center_rounded, const Color(0xFFB967FF)),
            const SizedBox(height: 16),
            _buildScheduleItem('Evening', 'Relaxation and mindfulness to end the day',
                Icons.bedtime_rounded, const Color(0xFFB967FF)),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFB967FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFFB967FF).withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: const Color(0xFFB967FF), size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'This schedule helps keep you healthy and balanced all day long.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF2D3142),
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildScheduleItem(String title, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 19, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 6),
                Text(description,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF666666), height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ========================================
// 2. HEALTHY HABITS DETAIL SCREEN
// ========================================
class HealthyHabitsDetailScreen extends StatelessWidget {
  const HealthyHabitsDetailScreen({Key? key}) : super(key: key);

  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // ✅ Back Arrow - EducationScreen కి తిరిగి వెళ్తుంది
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryColor, _secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        title: _buildLogoTitle(),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB967FF), Color(0xFF9F5BFF)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB967FF).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildHabitIconBox('9', Icons.directions_walk, 'Thousand\nsteps'),
                      _buildHabitIconBox('8', Icons.bedtime, 'Hours of\nsleep'),
                      _buildHabitIconBox('7', Icons.water_drop, 'Glasses of\nwater'),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildHabitIconBox('6', Icons.self_improvement, 'Minutes of\nmeditation'),
                      _buildHabitIconBox('5', Icons.apple, 'Serving of\nfruits'),
                      _buildHabitIconBox('4', Icons.accessibility_new, 'Breaks\nstretching'),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildHabitIconBox('3', Icons.restaurant, 'Healthy\nmeals'),
                      _buildHabitIconBox('2', Icons.menu_book, 'Hours\nreading'),
                      _buildHabitIconBox('1', Icons.fitness_center, 'Session of\nexercise'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'HEALTHY HABITS',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            Container(
              height: 4,
              width: 60,
              decoration: BoxDecoration(
                  color: const Color(0xFFB967FF),
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 25),
            const Text(
              'Aurascan offers simple healthy habits for the day:',
              style: TextStyle(
                  fontSize: 17, color: Color(0xFF2D3142), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            _buildHabitItem('Morning', 'Start with meditation or breathing', Icons.wb_twilight),
            _buildHabitItem('Exercise', 'Do some light yoga or stretching', Icons.sports_gymnastics),
            _buildHabitItem('Eat well', 'Have healthy meals', Icons.restaurant_menu),
            _buildHabitItem('Drink water', 'Stay hydrated', Icons.local_drink),
            _buildHabitItem('Relax', 'Take breaks to reduce stress', Icons.spa),
            _buildHabitItem('Evening', 'Wind down with meditation or stretching', Icons.nightlight),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFB967FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                    color: const Color(0xFFB967FF).withOpacity(0.3), width: 2),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      color: const Color(0xFFB967FF), size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'These habits keep you healthy and balanced.',
                      style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF2D3142),
                          height: 1.6,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitIconBox(String number, IconData icon, String label) {
    return Container(
      width: 95,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(number,
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildHabitItem(String title, String description, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFFB967FF).withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFB967FF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFFB967FF), size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142))),
                  const SizedBox(height: 4),
                  Text(description,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF666666), height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================
// 3. DO'S & DON'TS DETAIL SCREEN
// ========================================
class DosAndDontsDetailScreen extends StatelessWidget {
  const DosAndDontsDetailScreen({Key? key}) : super(key: key);

  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // ✅ Back Arrow - EducationScreen కి తిరిగి వెళ్తుంది
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryColor, _secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        title: _buildLogoTitle(),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB967FF), Color(0xFF9F5BFF)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB967FF).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Do's & Don'ts",
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'of Living a Healthy Life',
                    style: TextStyle(
                        fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.close_rounded, color: Colors.red[300], size: 40),
                              const SizedBox(height: 10),
                              const Text("Don'ts",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.check_rounded, color: Colors.green[300], size: 40),
                              const SizedBox(height: 10),
                              const Text("Do's",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "DO'S & DON'TS OF HEALTH",
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            Container(
              height: 4,
              width: 60,
              decoration: BoxDecoration(
                  color: const Color(0xFFB967FF),
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 30),
            // Do's Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF4CAF50).withOpacity(0.3), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.check_circle, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Text("Do:",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4CAF50))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildDoItem('1. Eat well'),
                  _buildDoItem('2. Exercise'),
                  _buildDoItem('3. Drink water'),
                  _buildDoItem('4. Sleep'),
                  _buildDoItem('5. Stay clean'),
                ],
              ),
            ),
            const SizedBox(height: 25),
            // Don'ts Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF44336).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFFF44336).withOpacity(0.3), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF44336),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.cancel, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Text("Don't:",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF44336))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildDontItem('1. Skip meals'),
                  _buildDontItem('2. Eat junk food'),
                  _buildDontItem('3. Smoke'),
                  _buildDontItem('4. Drink too much'),
                  _buildDontItem('5. Stress'),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildDoItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Color(0xFF4CAF50), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF2D3142),
                    fontWeight: FontWeight.w500,
                    height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildDontItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.cancel_outlined, color: Color(0xFFF44336), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF2D3142),
                    fontWeight: FontWeight.w500,
                    height: 1.5)),
          ),
        ],
      ),
    );
  }
}