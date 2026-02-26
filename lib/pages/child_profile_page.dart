import 'dart:convert';

import "package:feverdream_frontend/models/child.dart";
import "package:feverdream_frontend/models/child_event.dart";
import "package:feverdream_frontend/models/sensor.dart";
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

void _openRootHome(BuildContext context, {int index = 0}) {
  HomeScreen.navigateToTab(index);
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

  Child? _child;
  List<ChildEvent> _events = [];
  List<Sensor> _sensors = [];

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
        setState(() => _child = Child.fromJson(raw));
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
          _events = raw
              .whereType<Map<String, dynamic>>()
              .map(ChildEvent.fromJson)
              .toList();
        });
      }
    } else {
      debugPrint("ChildProfilePage: events load failed ${resp.statusCode}");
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
          _sensors = raw
              .whereType<Map<String, dynamic>>()
              .map(Sensor.fromJson)
              .toList();
        });
      }
    } else {
      debugPrint("ChildProfilePage: sensors load failed ${resp.statusCode}");
    }
  }

  void _computeStats() {
    final lastWeek = DateTime.now().subtract(const Duration(days: 7));

    int feverCount = 0;
    int seizureCount = 0;
    int medCount = 0;

    for (final e in _events) {
      if (e.occurredAt.isBefore(lastWeek)) continue;

      if (e.type == 'seizure') {
        seizureCount++;
      } else if (e.type == 'medication') {
        medCount++;
      } else if (e.type == 'note') {
        if (e.temperature != null && e.temperature! >= 38.0) {
          feverCount++;
        }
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

    final child = _child!;
    String ageLabel = 'Age: –';
    if (child.dateOfBirth != null) {
      try {
        final dob = DateTime.parse(child.dateOfBirth!);
        final now = DateTime.now();
        int years = now.year - dob.year;
        final hasBirthday = (now.month > dob.month) ||
            (now.month == dob.month && now.day >= dob.day);
        if (!hasBirthday) years--;
        if (years < 0) years = 0;
        ageLabel = 'Age: $years years';
      } catch (_) {}
    }

    final hasLinkedSensor = _sensors.isNotEmpty;
    final firstSensor = hasLinkedSensor ? _sensors.first : null;

    final historyTags = child.medicalHistory == null
        ? <String>[]
        : child.medicalHistory!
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
                          child.name,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Code: ${child.code ?? 'Unknown'}",
                          style: TextStyle(
                              color: c.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ageLabel,
                          style: TextStyle(
                              color: c.textSecondary, fontSize: 13),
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

                  ChildSection(
                    title: "Last Week's Statistics",
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Text("Fever Days: $feverDays",
                            style: TextStyle(
                                color: c.textPrimary, fontSize: 13)),
                        Text("Seizures: $seizures",
                            style: TextStyle(
                                color: c.textPrimary, fontSize: 13)),
                        Text("Medication Doses: $medicationDoses",
                            style: TextStyle(
                                color: c.textPrimary, fontSize: 13)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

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

                  ChildSection(
                    title: "Linked Sensors",
                    child: firstSensor != null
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
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SensorDetailsPage(
                                      childId: widget.childId,
                                      sensorId: firstSensor.id,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                firstSensor.name,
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
                                    builder: (_) => ScanSensorScreen(),
                                  ),
                                );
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

  // ── PDF generation ──────────────────────────────────────────────────────

  Future<void> _saveReportAsPdf() async {
    final child = _child!;
    final doc = pw.Document();
    final now = DateTime.now();
    final dateFmt = DateFormat('dd MMM yyyy, HH:mm');

    final sorted = [..._events]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => [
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
              _pdfRow('Name', child.name),
              _pdfRow('Code', child.code ?? ''),
              if (child.dateOfBirth != null)
                _pdfRow('Date of Birth', child.dateOfBirth!),
              if (child.medicalHistory != null &&
                  child.medicalHistory!.isNotEmpty)
                _pdfRow('Medical History', child.medicalHistory!),
            ],
          ),
          pw.SizedBox(height: 20),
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

    final safeName = child.name
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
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
          child: pw.Text(label,
              style: pw.TextStyle(
                  fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child:
              pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
        ),
      ],
    );
  }

  pw.Widget _buildPdfEventRow(ChildEvent e, DateFormat fmt) {
    final dateLabel = fmt.format(e.occurredAt.toLocal());

    String detail;
    switch (e.type) {
      case 'medication':
        final medName = e.medicationName ?? '';
        final dose = e.medicationDose ?? '';
        detail = [medName, if (dose.isNotEmpty) dose].join(' ');
        break;
      case 'seizure':
        final durStr = e.seizureDurationSec != null
            ? 'Duration: ${e.seizureDurationSec}s'
            : '';
        detail = [durStr, e.description ?? '']
            .where((s) => s.isNotEmpty)
            .join(' – ');
        break;
      default:
        detail = [
          if (e.temperature != null)
            '${e.temperature!.toStringAsFixed(1)} °C',
          e.description ?? '',
        ].where((s) => s.isNotEmpty).join(' – ');
    }

    final typeLabel = e.type[0].toUpperCase() + e.type.substring(1);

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
            child: pw.Text(typeLabel,
                style: pw.TextStyle(
                    fontSize: 10, fontWeight: pw.FontWeight.bold)),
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

  Widget _buildFeverProfileItem(IconData icon, String text) {
    final c = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFF8EC3), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: TextStyle(color: c.textPrimary, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildAccountCircle(String initials, Color color) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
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
