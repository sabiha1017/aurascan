// ignore_for_file: use_super_parameters, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'plans_screen.dart';
import 'profile_screen.dart';
import 'my_scans_screen.dart';
import 'education.dart';
import 'notifications.dart';
import 'queries_screen.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;
  final String package;

  const HomeScreen({
    Key? key,
    required this.name,
    required this.email,
    required this.package,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  int userId = 0;
  int? packageId;

  String currentName = '';
  String currentEmail = '';
  String currentPackage = '';

  @override
  void initState() {
    super.initState();

    currentName = widget.name;
    currentEmail = widget.email;
    currentPackage = widget.package;

    _loadUserData();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final loadedUserId = prefs.getInt('user_id') ?? 0;
    final loadedPackageId = prefs.getInt('package_id');

    final loadedName = prefs.getString('full_name') ?? widget.name;
    final loadedEmail = prefs.getString('email') ?? widget.email;
    final loadedPackage =
        prefs.getInt('package_id')?.toString() ?? widget.package;

    setState(() {
      userId = loadedUserId;
      packageId = loadedPackageId;
      currentName = loadedName;
      currentEmail = loadedEmail;
      currentPackage = loadedPackage;
    });

    debugPrint('🏠 Home Screen - Loaded user_id: $userId');
    debugPrint('📦 Home Screen - Loaded package_id: $packageId');
    debugPrint('👤 Home Screen - Name: $currentName');
    debugPrint('📧 Home Screen - Email: $currentEmail');
    debugPrint('📦 Home Screen - Package: $currentPackage');
  }

  void _navigateToProfile() async {
    if (userId == 0) await _loadUserData();
    debugPrint('📍 Navigating to Profile with user_id: $userId');
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          userId: userId,
          name: currentName,
          email: currentEmail,
          package: currentPackage,
        ),
      ),
    );
    if (mounted) {
      await _loadUserData();
      setState(() {});
    }
  }

  void _navigateToPlans() async {
    if (packageId == null) await _loadUserData();
    debugPrint('📦 Navigating to Plans Screen with package_id: $packageId');
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlansScreen(packageId: packageId),
      ),
    );
  }

  void _navigateToMyScans() async {
    if (userId == 0) await _loadUserData();
    debugPrint('📱 Navigating to My Scans with user_id: $userId');
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyScansScreen(userId: userId),
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color iconBgColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
        // ✅ Logo circle లో + AuraScan text
        title: Row(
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
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                ),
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
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: Column(
        children: [
          // Welcome Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Welcome to',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currentEmail,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.05,
                children: [
                  _buildMenuButton(
                    icon: Icons.person,
                    label: 'My Profile',
                    iconBgColor: const Color(0xFF6366F1),
                    onTap: _navigateToProfile,
                  ),
                  _buildMenuButton(
                    icon: Icons.card_membership,
                    label: 'My Plans',
                    iconBgColor: const Color(0xFF3B82F6),
                    onTap: _navigateToPlans,
                  ),
                  _buildMenuButton(
                    icon: Icons.qr_code_scanner,
                    label: 'My Scans',
                    iconBgColor: const Color(0xFF8B5CF6),
                    onTap: _navigateToMyScans,
                  ),
                  _buildMenuButton(
                    icon: Icons.help_outline,
                    label: 'Queries',
                    iconBgColor: const Color(0xFFEC4899),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QueriesScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuButton(
                    icon: Icons.school,
                    label: 'Education',
                    iconBgColor: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EducationScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuButton(
                    icon: Icons.notifications,
                    label: 'Notifications',
                    iconBgColor: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}