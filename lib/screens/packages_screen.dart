import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'scanner.dart';

class PackageConfig {
  static String getDuration(int packageId) {
    const map = {1: '1 Month', 2: '3 Months', 3: '6 Months'};
    return map[packageId] ?? '1 Month';
  }

  static IconData getIcon(int packageId) {
    const map = {
      1: Icons.workspace_premium,
      2: Icons.stars,
      3: Icons.diamond,
    };
    return map[packageId] ?? Icons.workspace_premium;
  }
}

// ============================================================

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({Key? key}) : super(key: key);

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  int selectedIndex = 0;
  late PageController _pageController;
  Timer? _autoScrollTimer;

  List<Map<String, dynamic>> packages = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    _fetchPackages();
  }

  Future<void> _fetchPackages() async {
    try {
      final response = await http.get(
        Uri.parse('https://aurascan.in/gadmin/api/pakages_view_mob_api.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          setState(() {
            packages = (data['data'] as List).map((pkg) {
              final int id = pkg['id'];
              return {
                'package_id': id,
                'name': pkg['name'],
                'price': '₹${pkg['price']}',
                'duration': PackageConfig.getDuration(id),
                'icon': PackageConfig.getIcon(id),
                'features': pkg['features'] ?? {},
              };
            }).toList();
            isLoading = false;
          });

          _startAutoScroll();
        } else {
          setState(() {
            errorMessage = 'Failed to load packages';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  void _startAutoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (mounted && _pageController.hasClients && packages.isNotEmpty) {
          final nextPage = (selectedIndex + 1) % packages.length;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _showFeaturesPopup(int packageId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => FeaturesPopup(packageId: packageId),
    );
  }

  Future<void> _continueToPayment() async {
    final selectedPackage = packages[selectedIndex];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScannerScreen(
          packageId: selectedPackage['package_id'].toString(),
          packageName: selectedPackage['name'],
          packagePrice: selectedPackage['price'],
          packageDuration: selectedPackage['duration'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E3F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB967FF),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                height: 36,
                width: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Choose Your Package',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFB967FF)),
            )
          : errorMessage != null
              ? _buildErrorWidget()
              : Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.50,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: packages.length,
                                onPageChanged: (index) =>
                                    setState(() => selectedIndex = index),
                                itemBuilder: (context, index) {
                                  final package = packages[index];
                                  final isSelected = selectedIndex == index;
                                  return _buildPackageCard(
                                      context, package, index, isSelected);
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildPageIndicator(),
                          ],
                        ),
                      ),
                    ),
                    _buildContinueButton(),
                  ],
                ),
    );
  }

  Widget _buildPackageCard(BuildContext context, Map<String, dynamic> package,
      int index, bool isSelected) {
    final int packageId = package['package_id'] as int;

    return GestureDetector(
      onTap: () {
        setState(() => selectedIndex = index);
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin:
            EdgeInsets.symmetric(horizontal: 8, vertical: isSelected ? 0 : 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFFB967FF) : Colors.transparent,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  const Color(0xFFB967FF).withOpacity(isSelected ? 0.3 : 0.15),
              blurRadius: isSelected ? 20 : 10,
              offset: Offset(0, isSelected ? 8 : 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header row - icon + check
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB967FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(package['icon'],
                        color: const Color(0xFFB967FF), size: 30),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFB967FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check,
                          color: Colors.white, size: 20),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Package name
              Text(
                '${package['name']} Package',
                style: const TextStyle(
                  color: Color(0xFF2D3142),
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),

              // Price only
              Text(
                package['price'],
                style: const TextStyle(
                  color: Color(0xFFB967FF),
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              const SizedBox(height: 24),

              // View Features Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showFeaturesPopup(packageId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB967FF),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon:
                      const Icon(Icons.list_alt, color: Colors.white, size: 18),
                  label: const Text(
                    'View Features',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        packages.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: selectedIndex == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: selectedIndex == index
                ? const Color(0xFFB967FF)
                : const Color(0xFFB967FF).withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _continueToPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB967FF),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 5,
            ),
            child: const Text(
              'Continue to Payment',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(errorMessage!,
              style: const TextStyle(fontSize: 16, color: Colors.red),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                isLoading = true;
                errorMessage = null;
              });
              _fetchPackages();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB967FF)),
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Features Popup — API integrated with package_id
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
      final response = await http.post(
        Uri.parse(
            'https://aurascan.in/gadmin/api/pakages_features_mob_api.php'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'package_id': widget.packageId.toString()},
      ).timeout(const Duration(seconds: 15));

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
                unique.add({
                  'feature_name': fname,
                  'is_included': f['is_included'] ?? true,
                });
              }
            }
            if (name.isNotEmpty) {
              parsed.add({'category': name, 'features': unique});
            }
          }

          setState(() {
            _categories = parsed;
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Failed to load features';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Server error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: $e';
      });
    }
  }

  IconData _getCategoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('chakra')) return Icons.circle_outlined;
    if (lower.contains('dhatu')) return Icons.water_drop_outlined;
    if (lower.contains('graha')) return Icons.stars_outlined;
    if (lower.contains('aura')) return Icons.blur_on;
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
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
                    child: Text(
                      'Package Features',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            if (_isLoading)
              const SizedBox(
                height: 100,
                child: Center(
                    child: CircularProgressIndicator(color: _primaryColor)),
              )
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 40, color: Colors.red[300]),
                    const SizedBox(height: 10),
                    Text(_errorMessage!,
                        style: TextStyle(color: Colors.grey[700]),
                        textAlign: TextAlign.center),
                  ],
                ),
              )
            else if (_categories.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Text('No features found.',
                    style: TextStyle(color: Colors.grey)),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final categoryName = cat['category'] as String;
                    final features =
                        cat['features'] as List<Map<String, dynamic>>;
                    final isExpanded =
                        _expandedCategories.contains(categoryName);

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isExpanded
                              ? _primaryColor
                              : const Color(0xFFE0E0E0),
                          width: isExpanded ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                if (isExpanded) {
                                  _expandedCategories.remove(categoryName);
                                } else {
                                  _expandedCategories.add(categoryName);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                        color: _primaryColor.withOpacity(0.12),
                                        shape: BoxShape.circle),
                                    child: Icon(_getCategoryIcon(categoryName),
                                        color: _primaryColor, size: 15),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      categoryName,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isExpanded
                                            ? _primaryColor
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: _primaryColor,
                                    size: 20,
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
                                  const Divider(
                                      height: 1, color: Color(0xFFEEEEEE)),
                                  const SizedBox(height: 6),
                                  ...features.map((f) {
                                    final fname = f['feature_name'] as String;
                                    final included = f['is_included'] as bool;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      child: Row(
                                        children: [
                                          Icon(
                                            included
                                                ? Icons.check_circle
                                                : Icons.cancel_outlined,
                                            color: included
                                                ? _primaryColor
                                                : Colors.grey[400],
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              fname,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: included
                                                    ? Colors.black87
                                                    : Colors.grey[400],
                                              ),
                                            ),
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
}
