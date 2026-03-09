// ignore_for_file: use_super_parameters, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'update_screen.dart';
import 'login_screen.dart';
import 'password.dart';
import 'home_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int? userId;
  final String name;
  final String email;
  final String package;
  final String phoneNumber;
  final String gender;
  final String dateOfBirth;
  final String city;
  final String address;
  final String zip;

  const ProfileScreen({
    Key? key,
    this.userId,
    required this.name,
    required this.email,
    required this.package,
    this.phoneNumber = '',
    this.gender = '',
    this.dateOfBirth = '',
    this.city = '',
    this.address = '',
    this.zip = '',
  }) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  int currentUserId = 0;
  String currentName = '';
  String currentEmail = '';
  String currentPackage = '';
  String currentPhoneNumber = '';
  String currentGender = '';
  String currentDateOfBirth = '';
  String currentCity = '';
  String currentAddress = '';
  String currentZip = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _primaryColor,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserId = widget.userId ?? prefs.getInt('user_id') ?? 0;
      currentName = prefs.getString('full_name') ?? widget.name;
      currentEmail = prefs.getString('email') ?? widget.email;
      currentPackage = prefs.getInt('package_id')?.toString() ?? widget.package;
      currentPhoneNumber = prefs.getString('phone') ?? widget.phoneNumber;
      currentGender = prefs.getString('gender') ?? widget.gender;
      currentDateOfBirth = prefs.getString('date_of_birth') ?? widget.dateOfBirth;
      currentCity = prefs.getString('city') ?? widget.city;
      currentAddress = prefs.getString('address') ?? widget.address;
      currentZip = prefs.getString('zip') ?? widget.zip;
    });
    debugPrint('👤 Profile Screen - User ID: $currentUserId');
    debugPrint('👤 Profile Screen - Name: $currentName, Email: $currentEmail');
  }

  void _showMenuOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Account Options',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 8),
                Divider(color: Colors.grey[100], height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  leading: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.logout_rounded, color: _primaryColor, size: 22),
                  ),
                  title: const Text('Logout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                  subtitle: const Text('Sign out from your account', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
                  onTap: () { Navigator.pop(context); _handleLogout(); },
                ),
                Divider(color: Colors.grey[100], height: 1, indent: 20, endIndent: 20),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  leading: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.delete_forever_rounded, color: Colors.red, size: 22),
                  ),
                  title: const Text('Delete My Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                  subtitle: const Text('Permanently delete your account', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
                  onTap: () { Navigator.pop(context); _handleDeleteAccount(); },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: Colors.grey[600]))),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (!mounted) return;
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _handleDeleteAccount() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text('Delete Account', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
          ],
        ),
        content: const Text('Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently deleted.', style: TextStyle(fontSize: 15)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: Colors.grey[600]))),
          ElevatedButton(
            onPressed: () async { Navigator.pop(context); await _deleteAccountAPI(); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccountAPI() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: _primaryColor)),
    );
    try {
      final url = Uri.parse('https://aurascan.in/gadmin/api/delete_mob_api.php?id=$currentUserId');
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (!mounted) return;
      Navigator.pop(context);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        bool isSuccess = false;
        if (data['status'] is bool) isSuccess = data['status'] == true;
        else if (data['status'] is String) isSuccess = data['status'].toString().toLowerCase() == 'success';
        if (isSuccess) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Account deleted successfully'), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
        } else { throw Exception(data['message'] ?? 'Failed to delete account'); }
      } else { throw Exception('Server error: ${response.statusCode}'); }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
    }
  }

  void _handleUpdateProfile() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => UpdateProfileScreen(userId: currentUserId, name: currentName, email: currentEmail, phoneNumber: currentPhoneNumber, gender: currentGender, dateOfBirth: currentDateOfBirth, package: currentPackage, city: currentCity, address: currentAddress, zip: currentZip)));
    if (result == true && mounted) {
      await _loadUserData();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Profile updated successfully!'), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
    }
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    final hasValue = value.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: _primaryColor.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: _primaryColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(hasValue ? value : 'Not provided', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: hasValue ? const Color(0xFF1F2937) : Colors.grey[400])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const HomeScreen(name: '', email: '', package: '')), (route) => false),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [_primaryColor, _secondaryColor], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        ),
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ Logo fix — padding: 2 so no cut
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 2))]),
              padding: const EdgeInsets.all(2),
              child: ClipOval(child: Image.asset('assets/images/logo.png', fit: BoxFit.contain)),
            ),
            const SizedBox(width: 10),
            const Text('AuraScan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5)),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.lock_outline, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PasswordScreen(userId: currentUserId)))),
          const SizedBox(width: 8),
        ],
        systemOverlayStyle: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            width: double.infinity, height: 54,
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [_primaryColor, _secondaryColor]), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _handleUpdateProfile,
                borderRadius: BorderRadius.circular(16),
                child: const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.edit, color: Colors.white, size: 22), SizedBox(width: 10), Text('Update My Profile', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white))])),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 4))]),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(onTap: _showMenuOptions, borderRadius: BorderRadius.circular(12), child: Padding(padding: const EdgeInsets.all(10), child: Icon(Icons.more_vert, color: _primaryColor, size: 24))),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(icon: Icons.person_outline, label: 'Full Name', value: currentName),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInfoRow(icon: Icons.email_outlined, label: 'Email Address', value: currentEmail),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInfoRow(icon: Icons.phone_outlined, label: 'Phone Number', value: currentPhoneNumber),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInfoRow(icon: Icons.wc_outlined, label: 'Gender', value: currentGender),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInfoRow(icon: Icons.cake_outlined, label: 'Date of Birth', value: currentDateOfBirth),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInfoRow(icon: Icons.location_city_outlined, label: 'City', value: currentCity),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInfoRow(icon: Icons.home_outlined, label: 'Address', value: currentAddress),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}