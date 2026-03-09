import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/packages_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aurascan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB967FF)),
        useMaterial3: true,
      ),
      // ✅ AuthChecker ను home గా set చేస్తున్నాం
      home: const AuthChecker(),
      debugShowCheckedModeBanner: false,
      
      // ✅ Named Routes Configuration
      routes: {
        '/login': (context) => const LoginScreen(),
        '/packages': (context) => const PackagesScreen(),
      },
      
      // ✅ onGenerateRoute for /home with parameters
      onGenerateRoute: (settings) {
        if (settings.name == '/home') {
          // Get user data from SharedPreferences for home route
          return MaterialPageRoute(
            builder: (context) => FutureBuilder<Map<String, dynamic>>(
              future: _getUserData(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    backgroundColor: Color(0xFFB967FF),
                    body: Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  );
                }

                final userData = snapshot.data ?? {};
                return HomeScreen(
                  name: userData['name'] ?? 'User',
                  email: userData['email'] ?? '',
                  package: userData['package'] ?? '0',
                );
              },
            ),
          );
        }
        return null;
      },
    );
  }

  // Helper function to get user data from SharedPreferences
  static Future<Map<String, dynamic>> _getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String fullName = prefs.getString('full_name') ?? '';
    String email = prefs.getString('email') ?? '';
    int? packageId = prefs.getInt('package_id');

    if (fullName.isEmpty) {
      fullName = email;
    }

    return {
      'name': fullName,
      'email': email,
      'package': packageId?.toString() ?? '0',
    };
  }
}

/// ✅ LOGIN STATUS CHECK చేసే Widget
class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Small delay for smooth transition
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    debugPrint('🔍 Checking login status: $isLoggedIn');

    if (!mounted) return;

    if (isLoggedIn) {
      // User logged in ఉంటే - data load చేసి navigate చేయండి
      final userId = prefs.getInt('user_id') ?? 0;
      String fullName = prefs.getString('full_name') ?? '';
      String email = prefs.getString('email') ?? '';
      int? packageId = prefs.getInt('package_id');

      if (fullName.isEmpty) {
        fullName = email;
      }

      debugPrint('✅ User logged in:');
      debugPrint('   - User ID: $userId');
      debugPrint('   - Name: $fullName');
      debugPrint('   - Email: $email');
      debugPrint('   - Package ID: $packageId');

      // Navigate based on package_id
      if (packageId == null) {
        debugPrint('📦 No package → PackagesScreen');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const PackagesScreen(),
          ),
        );
      } else {
        debugPrint('🏠 Has package (ID: $packageId) → HomeScreen');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              name: fullName,
              email: email,
              package: packageId.toString(),
            ),
          ),
        );
      }
    } else {
      // User logged in లేదు - LoginScreen కి వెళ్ళండి
      debugPrint('❌ User not logged in → LoginScreen');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Simple loading screen
    return const Scaffold(
      backgroundColor: Color(0xFFB967FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
            SizedBox(height: 20),
            Text(
              'Loading...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}