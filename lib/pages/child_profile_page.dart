import 'dart:convert';

import "package:feverdream_frontend/widgets/child_section.dart";
import "package:feverdream_frontend/widgets/child_tag.dart";
import "package:feverdream_frontend/pages/scan_sensor_screen.dart";
import "package:feverdream_frontend/pages/sensor_details_page.dart";
import "package:flutter/material.dart";
import "package:feverdream_frontend/widgets/app_scaffold.dart";
import "package:feverdream_frontend/home.dart";
import "package:feverdream_frontend/theme/app_colors.dart";
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Helper om vanaf subpagina's terug te keren naar het juiste
/// bottom-nav-item: bouwt gewoon opnieuw een HomeScreen.
void _openRootHome(BuildContext context, {int index = 0}) {
  // Navigate to the selected tab first
  HomeScreen.navigateToTab(index);
  // Then pop back to the HomeScreen
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class ChildProfilePage extends StatefulWidget {
  final int childId;

  const ChildProfilePage({
    super.key,
    required this.childId,
  });

  @override
  State<ChildProfilePage> createState() => _ChildProfilePageState();
}

class _ChildProfilePageState extends State<ChildProfilePage> {
  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _child;
  List<Map<String, dynamic>> _events = [];
  List<Map<String, dynamic>> _sensors = [];

  int feverDays = 0;
  int seizures = 0;
  int medicationDoses = 0;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await Future.wait([
        _fetchChild(),
        _fetchEvents(),
        _fetchSensors(),
      ]);
      _computeStats();
      setState(() {
        _loading = false;
      });
    } catch (e, st) {
      debugPrint("ChildProfilePage: exception $e\n$st");
      setState(() {
        _error = "Failed to load child profile: $e";
        _loading = false;
      });
    }
  }

  Future<void> _fetchChild() async {
    final uri = Uri.parse("$kBackendBaseUrl/children/${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is Map<String, dynamic>) {
        setState(() {
          _child = raw;
        });
      }
    } else {
      throw Exception("Could not load child (${resp.statusCode})");
    }
  }

  Future<void> _fetchEvents() async {
    final uri =
        Uri.parse("$kBackendBaseUrl/events/child/${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        setState(() {
          _events = raw.whereType<Map<String, dynamic>>().toList();
        });
      }
    } else {
      debugPrint(
          "ChildProfilePage: events load failed ${resp.statusCode}");
    }
  }

  Future<void> _fetchSensors() async {
    final uri =
        Uri.parse("$kBackendBaseUrl/sensors/child/${widget.childId}");
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      final raw = jsonDecode(resp.body);
      if (raw is List) {
        setState(() {
          _sensors = raw.whereType<Map<String, dynamic>>().toList();
        });
      }
    } else {
      debugPrint(
          "ChildProfilePage: sensors load failed ${resp.statusCode}");
    }
  }

  void _computeStats() {
    final now = DateTime.now();
    final lastWeek = now.subtract(const Duration(days: 7));

    int feverCount = 0;
    int seizureCount = 0;
    int medCount = 0;

    for (final e in _events) {
      try {
        final type = e['type'] as String?;
        final occurredAtStr = e['occurred_at'] as String?;
        if (occurredAtStr == null) continue;
        final occurredAt = DateTime.parse(occurredAtStr);
        if (occurredAt.isBefore(lastWeek)) continue;

        if (type == 'seizure') {
          seizureCount++;
        } else if (type == 'medication') {
          medCount++;
        } else if (type == 'note') {
          final temp = (e['temperature'] as num?)?.toDouble();
          if (temp != null && temp >= 38.0) {
            feverCount++;
          }
        }
      } catch (_) {
        continue;
      }
    }

    setState(() {
      feverDays = feverCount;
      seizures = seizureCount;
      medicationDoses = medCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (_loading) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: const SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null || _child == null) {
      return AppScaffoldWithNav(
        selectedIndex: 0,
        onDestinationSelected: (i) => _openRootHome(context, index: i),
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error ?? "Child not found"),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _loadAll,
                  child: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final name = _child!['name'] as String? ?? 'Child';
    final code = _child!['code'] as String? ?? 'Unknown';
    final dobStr = _child!['date_of_birth'] as String?;
    String ageLabel = 'Age: –';
    if (dobStr != null) {
      try {
        final dob = DateTime.parse(dobStr);
        final now = DateTime.now();
        int years = now.year - dob.year;
        final hasBirthday =
            (now.month > dob.month) ||
            (now.month == dob.month && now.day >= dob.day);
        if (!hasBirthday) years--;
        if (years < 0) years = 0;
        ageLabel = 'Age: $years years';
      } catch (_) {}
    }

    final hasLinkedSensor = _sensors.isNotEmpty;
    final firstSensor = hasLinkedSensor ? _sensors.first : null;
    final firstSensorName =
        firstSensor != null ? (firstSensor['name'] as String? ?? 'Sensor') : null;
    final firstSensorId = firstSensor != null ? firstSensor['id'] as int : null;

    // Simple medical history tags from comma-separated string
    final historyRaw = _child!['medical_history'] as String?;
    final historyTags = historyRaw == null
        ? <String>[]
        : historyRaw
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (i) => _openRootHome(context, index: i),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: c.headerBackground,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Child Profile",
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    color: c.textPrimary,
                    onPressed: _loadAll,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Profile Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: c.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        // Avatar/Illustration
                        ClipOval(
                          child: Image.asset(
                            'assets/images/child.png',
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          name,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Code: $code",
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ageLabel,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (historyTags.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            children: historyTags
                                .map((t) => ChildTag(label: t))
                                .toList(),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Fever Profile Section (still static; can later derive from events)
                  ChildSection(
                    title: "Fever Profile",
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFeverProfileItem(
                          Icons.access_time,
                          "Tends to spike in the evening (17–22 h)",
                        ),
                        const SizedBox(height: 8),
                        _buildFeverProfileItem(
                          Icons.medication,
                          "Temperature often drops about 20 minutes after medication",
                        ),
                        const SizedBox(height: 8),
                        _buildFeverProfileItem(
                          Icons.calendar_today,
                          "Higher risk days after vaccination",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Share Report Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.buttonBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _saveReportAsPdf,
                      child: const Text(
                        "Save report as PDF",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Last Week's Statistics
                  ChildSection(
                    title: "Last Week's Statistics",
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Text(
                          "Fever Days: $feverDays",
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          "Seizures: $seizures",
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          "Medication Doses: $medicationDoses",
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Linked Accounts (still static for now)
                  ChildSection(
                    title: "Linked Accounts",
                    child: Row(
                      children: [
                        _buildAccountCircle("EJ", c.buttonPink),
                        const SizedBox(width: 12),
                        _buildAccountCircle(
                            "AJ", const Color(0xFFB8D4FF)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Linked Sensors
                  ChildSection(
                    title: "Linked Sensors",
                    child: hasLinkedSensor
                        ? SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFB8D4FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16),
                              ),
                              onPressed: () {
                                if (firstSensorId == null) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SensorDetailsPage(
                                      childId: widget.childId,
                                      sensorId: firstSensorId,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                firstSensorName ?? "Sensor",
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFB8D4FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ScanSensorScreen(                            

                                  )));
                              },
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: Colors.black,
                                size: 24,
                              ),
                              label: const Text(
                                "Add Sensor",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PDF generation ────────────────────────────────────────────────────────

  Future<void> _saveReportAsPdf() async {
    final doc = pw.Document();
    final name = _child!['name'] as String? ?? 'Child';
    final code = _child!['code'] as String? ?? '';
    final dobStr = _child!['date_of_birth'] as String?;
    final historyRaw = _child!['medical_history'] as String? ?? '';
    final now = DateTime.now();
    final dateFmt = DateFormat('dd MMM yyyy, HH:mm');

    // Sort events newest-first
    final sorted = [..._events]..sort((a, b) {
        final ta =
            DateTime.tryParse(a['occurred_at'] as String? ?? '') ?? DateTime(0);
        final tb =
            DateTime.tryParse(b['occurred_at'] as String? ?? '') ?? DateTime(0);
        return tb.compareTo(ta);
      });

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => [
          // ── Title ──────────────────────────────────────────────────────
          pw.Text(
            'Child Health Report',
            style: pw.TextStyle(
                fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            'Generated: ${dateFmt.format(now)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 20),

          // ── Child Info ─────────────────────────────────────────────────
          pw.Text(
            'Child Information',
            style: pw.TextStyle(
                fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Table(
            columnWidths: {
              0: const pw.FixedColumnWidth(140),
              1: const pw.FlexColumnWidth(),
            },
            children: [
              _pdfRow('Name', name),
              _pdfRow('Code', code),
              if (dobStr != null) _pdfRow('Date of Birth', dobStr),
              if (historyRaw.isNotEmpty)
                _pdfRow('Medical History', historyRaw),
            ],
          ),
          pw.SizedBox(height: 20),

          // ── Last Week's Stats ──────────────────────────────────────────
          pw.Text(
            "Last Week's Statistics",
            style: pw.TextStyle(
                fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Table(
            columnWidths: {
              0: const pw.FixedColumnWidth(140),
              1: const pw.FlexColumnWidth(),
            },
            children: [
              _pdfRow('Fever Days', '$feverDays'),
              _pdfRow('Seizures', '$seizures'),
              _pdfRow('Medication Doses', '$medicationDoses'),
            ],
          ),
          pw.SizedBox(height: 20),

          // ── Event History ──────────────────────────────────────────────
          pw.Text(
            'Event History',
            style: pw.TextStyle(
                fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (sorted.isEmpty)
            pw.Text('No events recorded.',
                style: const pw.TextStyle(fontSize: 11))
          else
            ...sorted.map((e) => _buildPdfEventRow(e, dateFmt)),
        ],
      ),
    );

    final safeName = name.replaceAll(RegExp(r'[^\w\s-]'), '').trim().replaceAll(RegExp(r'\s+'), '_');
    final dateStamp = DateFormat('yyyy-MM-dd').format(now);
    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name: '${safeName}_report_$dateStamp',
    );
  }

  pw.TableRow _pdfRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Text(
            label,
            style: pw.TextStyle(
                fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
        ),
      ],
    );
  }

  pw.Widget _buildPdfEventRow(
      Map<String, dynamic> e, DateFormat fmt) {
    final type = e['type'] as String? ?? 'note';
    final occurredAt = DateTime.tryParse(e['occurred_at'] as String? ?? '');
    final dateLabel =
        occurredAt != null ? fmt.format(occurredAt.toLocal()) : '–';

    String detail;
    switch (type) {
      case 'medication':
        final medName = e['medication_name'] as String? ?? '';
        final dose = e['medication_dose'] as String? ?? '';
        detail = [medName, if (dose.isNotEmpty) dose].join(' ');
        break;
      case 'seizure':
        final dur = e['seizure_duration_sec'] as int?;
        detail = dur != null ? 'Duration: ${dur}s' : '';
        final desc = e['description'] as String?;
        if (desc != null && desc.isNotEmpty) {
          detail = [detail, desc].where((s) => s.isNotEmpty).join(' – ');
        }
        break;
      default:
        final temp = (e['temperature'] as num?)?.toDouble();
        final desc = e['description'] as String? ?? '';
        detail = [
          if (temp != null) '${temp.toStringAsFixed(1)} °C',
          desc,
        ].where((s) => s.isNotEmpty).join(' – ');
    }

    final typeLabel = type[0].toUpperCase() + type.substring(1);

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              typeLabel,
              style: pw.TextStyle(
                  fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(dateLabel,
                    style: const pw.TextStyle(fontSize: 10)),
                if (detail.isNotEmpty)
                  pw.Text(detail,
                      style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method for fever profile items with icons
  Widget _buildFeverProfileItem(IconData icon, String text) {
    final c = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFFFF8EC3),
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // Helper method for account circles
  Widget _buildAccountCircle(String initials, Color color) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
