// ignore_for_file: use_super_parameters, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  bool _isNameFocused = false;
  bool _isEmailFocused = false;
  bool _isPasswordFocused = false;

  static const Color _primaryColor = Color(0xFFB967FF);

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
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveRegisteredUserData({
    required String email,
    required String password,
    required int userId,
    required String fullName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', userId);
    await prefs.setString('email', email);
    await prefs.setString('password', password);
    await prefs.setString('full_name', fullName);
    await prefs.setString('registered_email', email);
    await prefs.setString('registered_password', password);
    await prefs.setInt('registered_user_id', userId);
    await prefs.setString('registered_full_name', fullName);
    await prefs.setBool('just_registered', true);
    await prefs.setBool('is_logged_in', false);
    debugPrint(
        '✅ Registration data saved - User ID: $userId, Email: $email, Name: $fullName');
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await _registerUser(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;

        if (response['success']) {
          final responseData = response['data'];
          int userId = 0;

          if (responseData['user_id'] != null) {
            userId = int.tryParse(responseData['user_id'].toString()) ?? 0;
          } else if (responseData['id'] != null) {
            userId = int.tryParse(responseData['id'].toString()) ?? 0;
          }

          debugPrint('🎉 Registration successful! User ID: $userId');

          if (userId == 0) {
            debugPrint('⚠️ Warning: user_id is 0 or not found in response');
          }

          final fullName = _nameController.text.trim();

          await _saveRegisteredUserData(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            userId: userId,
            fullName: fullName,
          );

          _showSnackBar(
            response['message'] ?? 'Registration Successful! 🎉',
            Colors.green,
          );

          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            }
          });
        } else {
          _showSnackBar(
            response['message'] ?? 'Registration failed. Please try again.',
            Colors.red,
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;
        _showSnackBar(
          'An error occurred. Please check your connection and try again.',
          Colors.red,
        );
        debugPrint('❌ Registration error: $e');
      }
    } else {
      _showSnackBar('Please fill all required fields correctly', Colors.red);
    }
  }

  Future<Map<String, dynamic>> _registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse(
        'https://aurascan.in/gadmin/api/signup_mob_api.php'
        '?full_name=${Uri.encodeComponent(fullName)}'
        '&email=${Uri.encodeComponent(email)}'
        '&password=${Uri.encodeComponent(password)}'
        '&phone='
        '&dob='
        '&gender=',
      );

      debugPrint('📤 Registration Request: $url');

      final response = await http.get(url).timeout(const Duration(seconds: 15));

      debugPrint('📥 Response Status: ${response.statusCode}');
      debugPrint('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        bool isSuccess = data['status'] == 'success' || data['success'] == true;
        return {
          'success': isSuccess,
          'message':
              data['message'] ?? data['msg'] ?? 'Registration successful',
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': 'Server error. Please try again later.',
        };
      }
    } catch (e) {
      debugPrint('❌ Registration API error: $e');
      return {
        'success': false,
        'message': 'Connection error. Please check your internet.',
      };
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
    
      appBar: AppBar(
        backgroundColor: _primaryColor,
        elevation: 0,
        automaticallyImplyLeading: false, 
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                height: 35,
                width: 35,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'AuraScan',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: _primaryColor,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                /// TITLE
                const Text(
                  'Create Your Account',
                  style: TextStyle(
                    fontSize: 26,
                    color: _primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Register to get started',
                  style: TextStyle(fontSize: 15, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 36),

                /// FULL NAME
                Focus(
                  onFocusChange: (hasFocus) {
                    setState(() => _isNameFocused = hasFocus);
                  },
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: TextFormField(
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      style: const TextStyle(fontSize: 15),
                      decoration: _inputDecoration(
                        label: 'Full Name',
                        hint: 'Enter your full name',
                        icon: Icons.person_outline,
                        focused: _isNameFocused,
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter your full name' : null,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                /// EMAIL
                Focus(
                  onFocusChange: (hasFocus) {
                    setState(() => _isEmailFocused = hasFocus);
                  },
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontSize: 15),
                      decoration: _inputDecoration(
                        label: 'Email',
                        hint: 'Enter your email',
                        icon: Icons.email_outlined,
                        focused: _isEmailFocused,
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please enter your email';
                        if (!value.contains('@')) return 'Enter valid email';
                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                /// PASSWORD
                Focus(
                  onFocusChange: (hasFocus) {
                    setState(() => _isPasswordFocused = hasFocus);
                  },
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(fontSize: 15),
                      decoration: _passwordDecoration(),
                      validator: (value) {
                        if (value!.isEmpty) return 'Enter password';
                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                /// REGISTER BUTTON
                Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'REGISTER',
                            style: TextStyle(
                              fontSize: 16,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 32),

                /// LOGIN LINK
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account? ",
                      style: TextStyle(fontSize: 15, color: Color(0xFF6B7280)),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 15,
                          color: _primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required bool focused,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(
        color: focused ? _primaryColor : const Color(0xFF6B7280),
        fontSize: 14,
      ),
      hintStyle: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 15),
      prefixIcon: Icon(
        icon,
        color: focused ? _primaryColor : Colors.grey,
        size: 20,
      ),
      filled: true,
      fillColor: const Color(0xFFFAFAFA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  InputDecoration _passwordDecoration() {
    return _inputDecoration(
      label: 'Password',
      hint: 'Enter your password',
      icon: Icons.lock_outline,
      focused: _isPasswordFocused,
    ).copyWith(
      suffixIcon: IconButton(
        icon: Icon(
          _obscurePassword
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: _isPasswordFocused ? _primaryColor : Colors.grey,
          size: 20,
        ),
        onPressed: () {
          setState(() => _obscurePassword = !_obscurePassword);
        },
      ),
    );
  }
}
