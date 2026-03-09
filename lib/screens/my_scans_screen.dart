// ignore_for_file: use_super_parameters, deprecated_member_use, unused_field, file_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'home_screen.dart'; // ✅ HomeScreen import

class ScanHistory {
  final int sNo;
  final int scanId;
  final String packageName;
  final String scanDate;
  final String scanTime;
  final String scanDatetime;
  final String rawDate;
  final List<ScanResult> results;

  ScanHistory({
    required this.sNo,
    required this.scanId,
    required this.packageName,
    required this.scanDate,
    required this.scanTime,
    required this.scanDatetime,
    required this.rawDate,
    required this.results,
  });

  factory ScanHistory.fromJson(Map<String, dynamic> json) {
    List<ScanResult> results = [];
    if (json['results'] != null) {
      results =
          (json['results'] as List).map((r) => ScanResult.fromJson(r)).toList();
    }
    return ScanHistory(
      sNo: json['s_no'] ?? 0,
      scanId: json['scan_id'] ?? 0,
      packageName: json['package_name']?.toString() ?? '',
      scanDate: json['scan_date']?.toString() ?? '',
      scanTime: json['scan_time']?.toString() ?? '',
      scanDatetime: json['scan_datetime']?.toString() ?? '',
      rawDate: json['raw_date']?.toString() ?? '',
      results: results,
    );
  }
}

class ScanResult {
  final String fieldLabel;
  final double value;
  final String fieldType;

  ScanResult({
    required this.fieldLabel,
    required this.value,
    required this.fieldType,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      fieldLabel: json['field_label']?.toString() ?? '',
      value: double.tryParse(json['value']?.toString() ?? '0') ?? 0,
      fieldType: json['field_type']?.toString() ?? 'number',
    );
  }
}

// ============================================================
// CATEGORY GROUPING
// ============================================================

const Map<String, List<String>> _categoryKeywords = {
  'Sapta Dhatus': [
    'dhatu', 'rasa', 'rakta', 'mamsa', 'meda', 'asthi', 'majja', 'shukra dhattu'
  ],
  'Chakra System': ['chakra', 'spleen', 'solar', 'heart'],
  'Nava Grahas': [
    'sun', 'surya', 'moon', 'chandra', 'mars', 'kuja', 'mercury', 'budha',
    'jupiter', 'guru', 'venus', 'shukra', 'saturn', 'shani', 'rahu', 'ketu'
  ],
  'Aura Analysis': ['blockage', 'magic', 'soul', 'mind', 'body', 'white', 'black'],
};

const Map<String, Color> _categoryColors = {
  'Sapta Dhatus': Color(0xFF667eea),
  'Chakra System': Color(0xFF11998e),
  'Nava Grahas': Color(0xFFfa709a),
  'Aura Analysis': Color(0xFF4facfe),
  'Other': Color(0xFF764ba2),
};

String _getCategory(String label) {
  final lower = label.toLowerCase();
  for (final entry in _categoryKeywords.entries) {
    for (final kw in entry.value) {
      if (lower.contains(kw)) return entry.key;
    }
  }
  return 'Other';
}

Color _getCatColor(String cat) =>
    _categoryColors[cat] ?? const Color(0xFF764ba2);

Map<String, List<ScanResult>> _groupResults(List<ScanResult> results) {
  final Map<String, List<ScanResult>> grouped = {};
  for (final r in results) {
    grouped.putIfAbsent(_getCategory(r.fieldLabel), () => []).add(r);
  }
  return grouped;
}

// ============================================================
// SHARED LOGO APP BAR TITLE WIDGET
// ============================================================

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

// ============================================================
// SCREEN 1 — MY SCANS LIST
// ============================================================

class MyScansScreen extends StatefulWidget {
  final int userId;
  const MyScansScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<MyScansScreen> createState() => _MyScansScreenState();
}

class _MyScansScreenState extends State<MyScansScreen> {
  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  List<ScanHistory> _scanHistory = [];
  bool _isLoading = true;
  String? _error;
  int _totalScans = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: _primaryColor,
      statusBarIconBrightness: Brightness.light,
    ));
    _fetchScanHistory();
  }

  Future<void> _fetchScanHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await http.get(Uri.parse(
        'https://aurascan.in/gadmin/api/get_scan_history_mob_api.php?user_id=${widget.userId}',
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          final scanData = data['data'];
          final List<dynamic>? historyJson =
              scanData['scan_history'] as List<dynamic>?;
          setState(() {
            _totalScans = scanData['total_scans'] ?? 0;
            _scanHistory = historyJson != null && historyJson.isNotEmpty
                ? historyJson.map((j) => ScanHistory.fromJson(j)).toList()
                : [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = data['message'] ?? 'Failed';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // ✅ Back Arrow - stack లో screen ఉంటే pop, లేకపోతే HomeScreen కి వెళ్తుంది
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomeScreen(name: '', email: '', package: ''),
                ),
                (route) => false,
              );
            }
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryColor))
          : _error != null
              ? _buildError()
              : _scanHistory.isEmpty
                  ? _buildEmpty()
                  : _buildList(),
    );
  }

  Widget _buildError() => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(_error!,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchScanHistory,
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12)),
            child: const Text('Retry'),
          ),
        ]),
      );

  Widget _buildEmpty() => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.document_scanner_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No scans yet',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text('Your scan history will appear here',
              style: TextStyle(fontSize: 14, color: Colors.grey[500])),
        ]),
      );

  Widget _buildList() => Column(children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [_primaryColor, _secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: _primaryColor.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.analytics_outlined, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Total Scans',
                      style: TextStyle(
                          color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(_totalScans.toString(),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                ])),
          ]),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _fetchScanHistory,
            color: _primaryColor,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _scanHistory.length,
              itemBuilder: (context, index) {
                return ScanHistoryCard(scan: _scanHistory[index]);
              },
            ),
          ),
        ),
      ]);
}

// ============================================================
// SCAN HISTORY CARD
// ============================================================

class ScanHistoryCard extends StatelessWidget {
  final ScanHistory scan;
  const ScanHistoryCard({Key? key, required this.scan}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.qr_code_scanner, size: 16, color: Color(0xFF7C3AED)),
                  const SizedBox(width: 6),
                  const Text('Scan Report',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                        color: const Color(0xFF11998e).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(scan.packageName,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF11998e), fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(scan.scanDate, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(scan.scanTime, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                ]),
              ]),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFB967FF)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ScanReportScreen(scan: scan))),
              icon: const Icon(Icons.visibility_outlined, size: 16, color: Color(0xFFB967FF)),
              label: const Text('View Report',
                  style: TextStyle(
                      color: Color(0xFFB967FF), fontSize: 13, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFB967FF)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ============================================================
// SCREEN 2 — SCAN REPORT
// ============================================================

class ScanReportScreen extends StatelessWidget {
  final ScanHistory scan;
  const ScanReportScreen({Key? key, required this.scan}) : super(key: key);

  static const Color _primaryColor = Color(0xFFB967FF);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    final grouped = _groupResults(scan.results);
    final total = scan.results.length;
    final avg = total > 0
        ? scan.results.map((r) => r.value).reduce((a, b) => a + b) / total
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // ✅ Back Arrow - MyScansScreen కి తిరిగి వెళ్తుంది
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _SummaryCards(total: total, avg: avg, cats: grouped.keys.length),
            const SizedBox(height: 16),
            _BarChartCard(results: scan.results),
            const SizedBox(height: 16),
            _DonutChartCard(grouped: grouped),
            const SizedBox(height: 16),
            _HorizontalBarCard(results: scan.results),
            const SizedBox(height: 16),
            ...grouped.entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _CategoryTable(catName: e.key, results: e.value),
                    ))
                .toList(),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }
}

// ============================================================
// SUMMARY CARDS
// ============================================================

class _SummaryCards extends StatelessWidget {
  final int total;
  final double avg;
  final int cats;
  const _SummaryCards({required this.total, required this.avg, required this.cats});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: _card(Icons.grid_3x3, 'Total\nParameters', '$total',
                const Color(0xFF667eea))),
        const SizedBox(width: 10),
        Expanded(
            child: _card(Icons.speed, 'Average\nEnergy',
                '${avg.toStringAsFixed(1)}%', const Color(0xFF11998e))),
        const SizedBox(width: 10),
        Expanded(
            child: _card(Icons.layers, 'Categories', '$cats', const Color(0xFF4facfe))),
      ]);

  Widget _card(IconData icon, String title, String value, Color color) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: color, width: 4)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(title,
              style: TextStyle(fontSize: 10, color: Colors.grey[600], fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[800])),
        ]),
      );
}

// ============================================================
// BAR CHART
// ============================================================

class _BarChartCard extends StatelessWidget {
  final List<ScanResult> results;
  const _BarChartCard({required this.results});

  Color _barColor(double v) {
    if (v >= 70) return const Color(0xFF198754);
    if (v >= 40) return const Color(0xFFffc107);
    return const Color(0xFFdc3545);
  }

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      icon: Icons.bar_chart,
      iconColor: Colors.red[400]!,
      title: 'Energy Level Visualization',
      height: 300,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Wrap(spacing: 12, children: [
          _legend(const Color(0xFF198754), 'High (≥70%)'),
          _legend(const Color(0xFFffc107), 'Medium'),
          _legend(const Color(0xFFdc3545), 'Low (<40%)'),
        ]),
      ),
      child: BarChart(BarChartData(
        maxY: 110,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Colors.black87,
            getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
              '${results[gi].fieldLabel}\n${rod.toY.toStringAsFixed(0)}%',
              const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
              sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 56,
            getTitlesWidget: (v, m) {
              final i = v.toInt();
              if (i < 0 || i >= results.length) return const SizedBox();
              var lbl = results[i].fieldLabel;
              if (lbl.length > 9) lbl = '${lbl.substring(0, 9)}..';
              return Transform.rotate(
                  angle: -0.7,
                  child: Text(lbl,
                      style: const TextStyle(fontSize: 8, color: Colors.black54)));
            },
          )),
          leftTitles: AxisTitles(
              sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 34,
            getTitlesWidget: (v, m) => Text('${v.toInt()}%',
                style: const TextStyle(fontSize: 9, color: Colors.black45)),
          )),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: Colors.grey.withOpacity(0.15), strokeWidth: 1)),
        borderData: FlBorderData(show: false),
        barGroups: results
            .asMap()
            .entries
            .map((e) => BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: e.value.value.clamp(0, 100),
                      color: _barColor(e.value.value),
                      width: results.length > 15 ? 7 : 13,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    )
                  ],
                ))
            .toList(),
      )),
    );
  }

  Widget _legend(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(t, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ]);
}

// ============================================================
// DONUT CHART
// ============================================================

class _DonutChartCard extends StatelessWidget {
  final Map<String, List<ScanResult>> grouped;
  const _DonutChartCard({required this.grouped});

  @override
  Widget build(BuildContext context) {
    final sections = grouped.entries.map((e) {
      final avg = e.value.map((r) => r.value).reduce((a, b) => a + b) / e.value.length;
      return PieChartSectionData(
          value: avg, color: _getCatColor(e.key), title: '', radius: 55);
    }).toList();

    return _ChartCard(
      icon: Icons.pie_chart,
      iconColor: Colors.green[600]!,
      title: 'Category Distribution',
      height: 220,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Wrap(
          spacing: 16,
          runSpacing: 8,
          children: grouped.keys
              .map((cat) => Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: _getCatColor(cat), shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(cat, style: const TextStyle(fontSize: 12)),
                  ]))
              .toList(),
        ),
      ),
      child: PieChart(PieChartData(
          sections: sections, sectionsSpace: 3, centerSpaceRadius: 50)),
    );
  }
}

// ============================================================
// HORIZONTAL BAR
// ============================================================

class _HorizontalBarCard extends StatelessWidget {
  final List<ScanResult> results;
  const _HorizontalBarCard({required this.results});

  Color _barColor(double v) {
    if (v >= 70) return const Color(0xFF198754);
    if (v >= 40) return const Color(0xFFffc107);
    return const Color(0xFFdc3545);
  }

  @override
  Widget build(BuildContext context) {
    final top10 = (List<ScanResult>.from(results)
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(10)
        .toList();

    return _ChartCard(
      icon: Icons.bar_chart,
      iconColor: Colors.red[400]!,
      title: 'Top Energy Parameters',
      height: 320,
      child: BarChart(BarChartData(
        maxY: 110,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Colors.black87,
            getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
              '${top10[gi].fieldLabel}\n${rod.toY.toStringAsFixed(0)}%',
              const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
              sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 110,
            getTitlesWidget: (v, m) {
              final i = v.toInt();
              if (i < 0 || i >= top10.length) return const SizedBox();
              var lbl = top10[i].fieldLabel;
              if (lbl.length > 16) lbl = '${lbl.substring(0, 16)}..';
              return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(lbl,
                      style: const TextStyle(fontSize: 9, color: Colors.black54),
                      textAlign: TextAlign.right));
            },
          )),
          bottomTitles: AxisTitles(
              sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, m) => Text('${v.toInt()}%',
                style: const TextStyle(fontSize: 9, color: Colors.black45)),
          )),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
            drawHorizontalLine: false,
            getDrawingVerticalLine: (_) =>
                FlLine(color: Colors.grey.withOpacity(0.15), strokeWidth: 1)),
        borderData: FlBorderData(show: false),
        barGroups: top10
            .asMap()
            .entries
            .map((e) => BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: e.value.value.clamp(0, 100),
                      color: _barColor(e.value.value),
                      width: 18,
                      borderRadius:
                          const BorderRadius.horizontal(right: Radius.circular(4)),
                    )
                  ],
                ))
            .toList(),
      )),
    );
  }
}

// ============================================================
// CATEGORY TABLE
// ============================================================

class _CategoryTable extends StatelessWidget {
  final String catName;
  final List<ScanResult> results;
  const _CategoryTable({required this.catName, required this.results});

  @override
  Widget build(BuildContext context) {
    final color = _getCatColor(catName);
    final avg = results.map((r) => r.value).reduce((a, b) => a + b) / results.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Icon(Icons.grid_view, color: color, size: 18),
              const SizedBox(width: 8),
              Text(catName,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
            ]),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                border: Border.all(color: color.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Avg: ${avg.toStringAsFixed(1)}%',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        Container(
          color: Colors.grey[50],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: const Row(children: [
            Expanded(
                flex: 5,
                child: Text('Parameter',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54))),
            SizedBox(
                width: 45,
                child: Text('Value',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54))),
            SizedBox(
                width: 65,
                child: Text('Range',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54))),
            SizedBox(
                width: 55,
                child: Text('Status',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54))),
          ]),
        ),
        ...results
            .asMap()
            .entries
            .map((e) => _TableRow(result: e.value, isEven: e.key.isEven))
            .toList(),
      ]),
    );
  }
}

class _TableRow extends StatelessWidget {
  final ScanResult result;
  final bool isEven;
  const _TableRow({required this.result, required this.isEven});

  @override
  Widget build(BuildContext context) {
    final Color statusColor;
    final String statusText;

    if (result.value >= 70) {
      statusColor = const Color(0xFF198754);
      statusText = 'High';
    } else if (result.value >= 40) {
      statusColor = const Color(0xFFffc107);
      statusText = 'Medium';
    } else {
      statusColor = const Color(0xFFdc3545);
      statusText = 'Low';
    }

    return Container(
      color: isEven ? Colors.white : Colors.grey[50],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(
            flex: 5,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(result.fieldLabel,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87))),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (result.value / 100).clamp(0.0, 1.0),
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  minHeight: 5,
                ),
              ),
            ])),
        SizedBox(
            width: 45,
            child: Text(result.value.toStringAsFixed(0),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF667eea)))),
        const SizedBox(
            width: 65,
            child: Text('0 - 100',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.black38))),
        SizedBox(
            width: 55,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(6)),
              child: Text(statusText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
            )),
      ]),
    );
  }
}

// ============================================================
// CHART CARD WRAPPER
// ============================================================

class _ChartCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final double height;
  final Widget child;
  final Widget? footer;

  const _ChartCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.height,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          ]),
        ),
        const Divider(height: 1),
        SizedBox(
            height: height,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 8), child: child)),
        if (footer != null) footer!,
      ]),
    );
  }
}