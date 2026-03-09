import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PlansScreen extends StatefulWidget {
  const PlansScreen({Key? key, int? packageId}) : super(key: key);

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  Map<String, dynamic>? _packageData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: _primaryColor,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _fetchPackages();
  }

  Future<void> _fetchPackages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final packageId = prefs.getInt('package_id') ?? 0;

      if (packageId == 0) {
        setState(() { _isLoading = false; _errorMessage = 'No package assigned'; });
        return;
      }

      final response = await http
          .get(Uri.parse('https://aurascan.in/gadmin/api/pakages_view_mob_api.php'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          final packages = data['data'] as List;
          final foundPackage = packages.firstWhere(
            (pkg) => pkg['id'] == packageId,
            orElse: () => null,
          );
          if (foundPackage != null) {
            setState(() {
              _packageData = {
                'package_id': foundPackage['id'] as int,
                'name': foundPackage['name'],
                'price': foundPackage['price'].toString(),
              };
              _isLoading = false;
            });
          } else {
            setState(() { _isLoading = false; _errorMessage = 'Package not found'; });
          }
        } else {
          setState(() { _isLoading = false; _errorMessage = 'Failed to load'; });
        }
      } else {
        setState(() { _isLoading = false; _errorMessage = 'Server error'; });
      }
    } catch (e) {
      setState(() { _isLoading = false; _errorMessage = 'Error: $e'; });
    }
  }

  void _showFeaturesPopup() {
    final int pkgId = _packageData!['package_id'] ?? 1;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => FeaturesPopup(packageId: pkgId),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle, color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              clipBehavior: Clip.antiAlias,
              child: ClipOval(child: Image.asset('assets/images/logo.png', fit: BoxFit.cover)),
            ),
            const SizedBox(width: 10),
            const Text('AuraScan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5)),
          ],
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryColor))
          : _errorMessage != null
              ? _buildErrorView()
              : _packageData == null
                  ? _buildNoPackageView()
                  : _buildPackageCard(),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(_errorMessage ?? 'Error', style: TextStyle(fontSize: 16, color: Colors.grey[700]), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () { setState(() { _isLoading = true; _errorMessage = null; }); _fetchPackages(); },
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoPackageView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No package assigned', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageCard() {
    final int pkgId = _packageData!['package_id'] ?? 1;
    final price = _packageData!['price']?.toString() ?? '0';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _primaryColor, width: 2),
            boxShadow: [BoxShadow(color: _primaryColor.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: _primaryColor.withOpacity(0.15), shape: BoxShape.circle),
                    child: Icon(PackagePlanConfig.getIcon(pkgId), color: _primaryColor, size: 28),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(color: _primaryColor, shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: Colors.white, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                _packageData!['name'] ?? 'Package',
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text('Package', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
              const SizedBox(height: 28),
              Text('₹$price', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold, color: _primaryColor)),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _showFeaturesPopup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.list_alt, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('View Features', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ...[
                'Full Aura Reading',
                'Scan History',
                'Dedicated Support',
                'Premium Reports',
              ].map((feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 22, height: 22,
                          decoration: BoxDecoration(color: _primaryColor.withOpacity(0.12), shape: BoxShape.circle),
                          child: const Icon(Icons.check, color: _primaryColor, size: 14),
                        ),
                        const SizedBox(width: 10),
                        Text(feature, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Features Popup
// ============================================================
class FeaturesPopup extends StatefulWidget {
  final int packageId;
  const FeaturesPopup({Key? key, required this.packageId}) : super(key: key);

  @override
  State<FeaturesPopup> createState() => _FeaturesPopupState();
}

class _FeaturesPopupState extends State<FeaturesPopup> {
  static const Color _primaryColor = Color(0xFFB967FF);

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _categories = [];
  final Set<String> _expandedCategories = {};

  @override
  void initState() {
    super.initState();
    _fetchFeatures();
  }

  Future<void> _fetchFeatures() async {
    try {
      final response = await http
          .post(
            Uri.parse('https://aurascan.in/gadmin/api/pakages_features_mob_api.php'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {'package_id': widget.packageId.toString()},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final isSuccess = data['status'] == true || data['status'] == 'success';

        if (isSuccess && data['package'] != null) {
          final rawCategories = data['package']['categories'] as List;
          final List<Map<String, dynamic>> parsed = [];

          for (final cat in rawCategories) {
            final name = cat['category']?.toString() ?? '';
            final rawFeatures = cat['features'] as List;
            final seen = <String>{};
            final unique = <Map<String, dynamic>>[];
            for (final f in rawFeatures) {
              final fname = f['feature_name']?.toString() ?? '';
              if (fname.isNotEmpty && seen.add(fname)) {
                unique.add({'feature_name': fname, 'is_included': f['is_included'] ?? true});
              }
            }
            if (name.isNotEmpty) parsed.add({'category': name, 'features': unique});
          }

          setState(() { _categories = parsed; _isLoading = false; });
        } else {
          setState(() { _isLoading = false; _errorMessage = 'Failed to load features'; });
        }
      } else {
        setState(() { _isLoading = false; _errorMessage = 'Server error: ${response.statusCode}'; });
      }
    } catch (e) {
      setState(() { _isLoading = false; _errorMessage = 'Error: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      // ✅ Key fix: insetPadding తో screen sides కి space ఇస్తాం
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 120),
      child: Container(
        // ✅ maxHeight set — content తక్కువగా ఉంటే shrink అవుతుంది
        constraints: const BoxConstraints(maxHeight: 480),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        // ✅ Column with mainAxisSize.min — content size కి తగ్గట్టు
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: _primaryColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.list_alt, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Package Features',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // ✅ Loading — fixed small height, popup చిన్నగా ఉంటుంది
            if (_isLoading)
              const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator(color: _primaryColor)),
              )
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 40, color: Colors.red[300]),
                    const SizedBox(height: 10),
                    Text(_errorMessage!, style: TextStyle(color: Colors.grey[700]), textAlign: TextAlign.center),
                  ],
                ),
              )
            else if (_categories.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Text('No features found.', style: TextStyle(color: Colors.grey)),
              )
            else
              // ✅ Flexible + ListView — scroll works, won't overflow
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final categoryName = cat['category'] as String;
                    final features = cat['features'] as List<Map<String, dynamic>>;
                    final isExpanded = _expandedCategories.contains(categoryName);

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isExpanded ? _primaryColor : const Color(0xFFE0E0E0),
                          width: isExpanded ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                if (isExpanded) _expandedCategories.remove(categoryName);
                                else _expandedCategories.add(categoryName);
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(color: _primaryColor.withOpacity(0.12), shape: BoxShape.circle),
                                    child: Icon(_getCategoryIcon(categoryName), color: _primaryColor, size: 15),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(categoryName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isExpanded ? _primaryColor : Colors.black87,
                                        )),
                                  ),
                                  Icon(
                                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                    color: _primaryColor, size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                              child: Column(
                                children: [
                                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                                  const SizedBox(height: 6),
                                  ...features.map((f) {
                                    final fname = f['feature_name'] as String;
                                    final included = f['is_included'] as bool;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 5),
                                      child: Row(
                                        children: [
                                          Icon(
                                            included ? Icons.check_circle : Icons.cancel_outlined,
                                            color: included ? _primaryColor : Colors.grey[400],
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(fname,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: included ? Colors.black87 : Colors.grey[400],
                                                )),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('chakra')) return Icons.circle_outlined;
    if (lower.contains('dhatu')) return Icons.water_drop_outlined;
    if (lower.contains('graha')) return Icons.stars_outlined;
    if (lower.contains('aura')) return Icons.blur_on;
    return Icons.category_outlined;
  }
}

// ============================================================
// Package Config
// ============================================================
class PackagePlanConfig {
  static IconData getIcon(int id) {
    const map = {1: Icons.workspace_premium, 2: Icons.stars, 3: Icons.diamond};
    return map[id] ?? Icons.workspace_premium;
  }
}