import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateProfileScreen extends StatefulWidget {
  final int? userId;
  final String name;
  final String email;
  final String phoneNumber;
  final String gender;
  final String dateOfBirth;
  final String city;
  final String address;
  final String zip;

  const UpdateProfileScreen({
    Key? key,
    this.userId,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.gender,
    required this.dateOfBirth,
    required String package,
    this.city = '',
    this.address = '',
    this.zip = '',
  }) : super(key: key);

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _dobController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;
  late TextEditingController _zipController;

  String? _selectedGender;
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];

  bool _isLoading = false;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phoneNumber);
    _dobController = TextEditingController(text: widget.dateOfBirth);
    _cityController = TextEditingController(text: widget.city);
    _addressController = TextEditingController(text: widget.address);
    _zipController = TextEditingController(text: widget.zip);
    _selectedGender = widget.gender.isNotEmpty ? widget.gender : null;

    if (widget.userId != null) {
      _userId = widget.userId;
      _loadAdditionalUserData();
    } else {
      _loadUserData();
    }

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getInt('user_id');
      if (_cityController.text.isEmpty) {
        _cityController.text = prefs.getString('city') ?? '';
      }
      if (_addressController.text.isEmpty) {
        _addressController.text = prefs.getString('address') ?? '';
      }
      if (_zipController.text.isEmpty) {
        _zipController.text = prefs.getString('zip') ?? '';
      }
    });
  }

  Future<void> _loadAdditionalUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_cityController.text.isEmpty) {
        _cityController.text = prefs.getString('city') ?? '';
      }
      if (_addressController.text.isEmpty) {
        _addressController.text = prefs.getString('address') ?? '';
      }
      if (_zipController.text.isEmpty) {
        _zipController.text = prefs.getString('zip') ?? '';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? initialDate;
    try {
      final parts = _dobController.text.split('/');
      if (parts.length == 3) {
        initialDate = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (e) {
      initialDate = DateTime(1995);
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime(1995),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryColor,
              onPrimary: Colors.white,
              onSurface: Color(0xFF1F2937),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Future<void> _handleUpdate() async {
    if (_userId == null) {
      _showSnackBar('User ID not found. Please login again.', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _updateProfile();
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      if (response['success']) {
        await _updateLocalData();
        _showSnackBar(
          response['message'] ?? 'Profile updated successfully! 🎉',
          Colors.green,
        );
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) Navigator.pop(context, true);
        });
      } else {
        _showSnackBar(
          response['message'] ?? 'Update failed. Please try again.',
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
    }
  }

  Future<Map<String, dynamic>> _updateProfile() async {
    try {
      final queryParams = <String, String>{
        'user_id': _userId.toString(),
      };

      if (_nameController.text.trim().isNotEmpty) {
        queryParams['full_name'] = _nameController.text.trim();
      }
      if (_emailController.text.trim().isNotEmpty) {
        queryParams['email'] = _emailController.text.trim();
      }
      if (_phoneController.text.trim().isNotEmpty) {
        queryParams['phone'] = _phoneController.text.trim();
      }
      if (_selectedGender != null) {
        queryParams['gender'] = _selectedGender!;
      }
      if (_cityController.text.trim().isNotEmpty) {
        queryParams['city'] = _cityController.text.trim();
      }
      if (_addressController.text.trim().isNotEmpty) {
        queryParams['address'] = _addressController.text.trim();
      }
      if (_zipController.text.trim().isNotEmpty) {
        queryParams['zip'] = _zipController.text.trim();
      }

      final uri = Uri.parse(
        'https://aurascan.in/gadmin/api/update_profile_mob_api.php',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        bool isSuccess = data['status'] == 'success' ||
            data['success'] == true ||
            data['status'] == 'true';

        return {
          'success': isSuccess,
          'message': data['message'] ??
              data['msg'] ??
              (isSuccess ? 'Profile updated successfully' : 'Update failed'),
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': 'Server error. Please try again later.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error. Please check your internet.',
      };
    }
  }

  Future<void> _updateLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    if (_nameController.text.trim().isNotEmpty) {
      await prefs.setString('full_name', _nameController.text.trim());
    }
    if (_emailController.text.trim().isNotEmpty) {
      await prefs.setString('email', _emailController.text.trim());
    }
    if (_phoneController.text.trim().isNotEmpty) {
      await prefs.setString('phone', _phoneController.text.trim());
    }
    if (_selectedGender != null) {
      await prefs.setString('gender', _selectedGender!);
    }
    if (_dobController.text.trim().isNotEmpty) {
      await prefs.setString('date_of_birth', _dobController.text.trim());
    }
    if (_cityController.text.trim().isNotEmpty) {
      await prefs.setString('city', _cityController.text.trim());
    }
    if (_addressController.text.trim().isNotEmpty) {
      await prefs.setString('address', _addressController.text.trim());
    }
    if (_zipController.text.trim().isNotEmpty) {
      await prefs.setString('zip', _zipController.text.trim());
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              readOnly: readOnly,
              onTap: onTap,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                labelStyle: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                hintStyle: TextStyle(fontSize: 15, color: Colors.grey[400]),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.only(top: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.wc_outlined, color: _primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: InputDecoration(
                labelText: 'Gender',
                labelStyle: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.only(top: 8),
              ),
              dropdownColor: Colors.white,
              icon: const Icon(Icons.keyboard_arrow_down, color: _primaryColor, size: 22),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
              hint: Text(
                'Select gender',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w500,
                ),
              ),
              items: _genderOptions.map((String gender) {
                return DropdownMenuItem<String>(
                  value: gender,
                  child: Text(gender),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGender = newValue;
                });
              },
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
        // ✅ Back Arrow - Profile Screen కి వెళ్తుంది
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.pop(context);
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
      // ✅ Update Button bottomNavigationBar లో పెట్టాం - cut అవ్వదు
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_primaryColor, _secondaryColor],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isLoading ? null : _handleUpdate,
                borderRadius: BorderRadius.circular(16),
                child: Center(
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.update, color: Colors.white, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Update Profile',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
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
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    _buildInputField(
                      controller: _nameController,
                      icon: Icons.person_outline,
                      label: 'Full Name',
                      hint: 'Enter your full name',
                    ),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInputField(
                      controller: _emailController,
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      hint: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInputField(
                      controller: _phoneController,
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      hint: 'Enter phone number',
                      keyboardType: TextInputType.phone,
                    ),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildGenderDropdown(),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInputField(
                      controller: _dobController,
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth',
                      hint: 'DD/MM/YYYY',
                      readOnly: true,
                      onTap: () => _selectDate(context),
                    ),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInputField(
                      controller: _cityController,
                      icon: Icons.location_city_outlined,
                      label: 'City',
                      hint: 'Enter your city',
                    ),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInputField(
                      controller: _addressController,
                      icon: Icons.home_outlined,
                      label: 'Address',
                      hint: 'Enter your address',
                    ),
                    Divider(color: Colors.grey[200], height: 1, indent: 20, endIndent: 20),
                    _buildInputField(
                      controller: _zipController,
                      icon: Icons.pin_drop_outlined,
                      label: 'ZIP Code',
                      hint: 'Enter ZIP code',
                      keyboardType: TextInputType.number,
                    ),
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