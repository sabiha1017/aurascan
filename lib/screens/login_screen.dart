// ignore_for_file: use_super_parameters, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'packages_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _rememberMe = false;
  bool _obscurePassword = true;

  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _backgroundColor = Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _primaryColor,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> _loadRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool('remember_me') ?? false;
    if (rememberMe) {
      setState(() {
        _rememberMe = true;
        _emailController.text = prefs.getString('saved_email') ?? '';
        _passwordController.text = prefs.getString('saved_password') ?? '';
      });
    }
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool('remember_me', true);
      await prefs.setString('saved_email', _emailController.text);
      await prefs.setString('saved_password', _passwordController.text);
    } else {
      await prefs.remove('remember_me');
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
    }
  }

  Future<Map<String, dynamic>> _loginUser({
    required String email,
    required String password,
  }) async {
    try {
      print('📤 Login Request Started');
      print('📧 Email: $email');

      final queryParams = {'email': email, 'password': password};
      final url = Uri.parse('https://aurascan.in/gadmin/api/login_api.php')
          .replace(queryParameters: queryParams);

      print('🔗 API URL: ${url.toString().replaceAll(password, '***')}');

      final response = await http.get(url).timeout(const Duration(seconds: 15));

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          print('🎉 Login successful!');
          print('👤 User ID: ${data['user']['id']}');
          print('📦 Package ID from API: ${data['user']['package_id']}');
          return data;
        } else {
          throw Exception(data['message'] ?? 'Login failed');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Login API error: $e');
      rethrow;
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await _loginUser(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      await _saveCredentials();
      await _saveUserData(response);
      await _navigateBasedOnPackage(response);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _saveUserData(Map<String, dynamic> response) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = response['user'];
      final userDetails = response['user_details'];

      print('💾 Saving user data - User ID: ${user['id']}');

      await prefs.setInt('user_id', user['id']);
      await prefs.setString('email', user['email'] ?? '');
      await prefs.setInt('role_id', user['role_id'] ?? 3);
      await prefs.setInt('status', user['status'] ?? 1);

      if (user['full_name'] != null && user['full_name'].toString().isNotEmpty) {
        await prefs.setString('full_name', user['full_name'].toString());
      }
      if (user['created_at'] != null) {
        await prefs.setString('created_at', user['created_at'].toString());
      }
      if (user['last_login'] != null && user['last_login'].toString() != 'null') {
        await prefs.setString('last_login', user['last_login'].toString());
      }

      final apiPackageId = user['package_id'];
      print('🔍 API Package ID: $apiPackageId (Type: ${apiPackageId.runtimeType})');

      if (apiPackageId != null &&
          apiPackageId.toString() != 'null' &&
          apiPackageId.toString() != '0' &&
          apiPackageId.toString().isNotEmpty) {
        final packageIdInt = int.parse(apiPackageId.toString());
        await prefs.setInt('package_id', packageIdInt);
        print('✅ Package ID saved from API: $packageIdInt');
      } else {
        print('ℹ️ API package_id null — keeping existing local package_id');
      }

      if (userDetails != null) {
        if (userDetails['full_name'] != null &&
            userDetails['full_name'].toString() != 'null' &&
            userDetails['full_name'].toString().isNotEmpty) {
          await prefs.setString('full_name', userDetails['full_name'].toString());
        }
        if (userDetails['phone'] != null &&
            userDetails['phone'].toString() != 'null' &&
            userDetails['phone'].toString().isNotEmpty) {
          await prefs.setString('phone', userDetails['phone'].toString());
        }
        if (userDetails['image'] != null &&
            userDetails['image'].toString() != 'null' &&
            userDetails['image'].toString().isNotEmpty) {
          await prefs.setString('image_url', userDetails['image'].toString());
        }
        if (userDetails['gender'] != null &&
            userDetails['gender'].toString() != 'null' &&
            userDetails['gender'].toString().isNotEmpty) {
          await prefs.setString('gender', userDetails['gender'].toString());
        }
        if (userDetails['date_of_birth'] != null &&
            userDetails['date_of_birth'].toString() != 'null' &&
            userDetails['date_of_birth'].toString().isNotEmpty) {
          await prefs.setString('date_of_birth', userDetails['date_of_birth'].toString());
        }
        if (userDetails['age'] != null &&
            userDetails['age'].toString() != 'null' &&
            userDetails['age'].toString().isNotEmpty) {
          await prefs.setString('age', userDetails['age'].toString());
        }
        if (userDetails['address'] != null &&
            userDetails['address'].toString() != 'null' &&
            userDetails['address'].toString().isNotEmpty) {
          await prefs.setString('address', userDetails['address'].toString());
        }
        if (userDetails['city'] != null &&
            userDetails['city'].toString() != 'null' &&
            userDetails['city'].toString().isNotEmpty) {
          await prefs.setString('city', userDetails['city'].toString());
        }
        if (userDetails['zip'] != null &&
            userDetails['zip'].toString() != 'null' &&
            userDetails['zip'].toString().isNotEmpty) {
          await prefs.setString('zip', userDetails['zip'].toString());
        }
      }

      await prefs.setBool('is_logged_in', true);
      print('✅ User data saved successfully');
    } catch (e) {
      print('❌ Error saving user data: $e');
      rethrow;
    }
  }

  Future<void> _navigateBasedOnPackage(Map<String, dynamic> response) async {
    final prefs = await SharedPreferences.getInstance();
    final user = response['user'];
    final userDetails = response['user_details'];

    final localPackageId = prefs.getInt('package_id') ?? 0;

    String userName = user['email'] ?? '';
    if (user['full_name'] != null &&
        user['full_name'].toString() != 'null' &&
        user['full_name'].toString().isNotEmpty) {
      userName = user['full_name'].toString();
    } else if (userDetails?['full_name'] != null &&
        userDetails?['full_name'].toString() != 'null' &&
        userDetails!['full_name'].toString().isNotEmpty) {
      userName = userDetails['full_name'].toString();
    }

    final userEmail = user['email'] ?? '';

    print('🧭 Navigation Decision:');
    print('   - User ID: ${user['id']}');
    print('   - Display Name: $userName');
    print('   - Local Package ID: $localPackageId');

    if (localPackageId == 0) {
      print('📦 ❌ No package → PackagesScreen');
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const PackagesScreen()),
        );
      }
    } else {
      print('📦 ✅ Package exists: $localPackageId → HomeScreen');
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              name: userName,
              email: userEmail,
              package: localPackageId.toString(),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        elevation: 0,
        automaticallyImplyLeading: false, // ✅ Back arrow remove
        title: const Text(
          'AuraScan',
          style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: _primaryColor,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ✅ Logo
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 100,
                      width: 100,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Welcome Back!',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Login to your account',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'Enter your email',
                      prefixIcon: const Icon(Icons.email_outlined, color: _primaryColor),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: _primaryColor, width: 2)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Please enter your email';
                      if (!value.contains('@'))
                        return 'Please enter a valid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(Icons.lock_outline, color: _primaryColor),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: _primaryColor),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: _primaryColor, width: 2)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Please enter your password';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Remember Me & Forgot Password
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (value) =>
                                setState(() => _rememberMe = value ?? false),
                            activeColor: _primaryColor,
                          ),
                          const Text('Remember me'),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Forgot Password feature coming soon'),
                                duration: Duration(seconds: 2)),
                          );
                        },
                        child: const Text('Forgot Password?',
                            style: TextStyle(color: _primaryColor)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Login Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('LOGIN',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.2)),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Register Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account? "),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                                builder: (context) => const RegisterPage()),
                          );
                        },
                        child: const Text('Register',
                            style: TextStyle(
                                color: _primaryColor,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}