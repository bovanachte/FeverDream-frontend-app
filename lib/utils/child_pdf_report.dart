import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/child/child_event.dart';
import 'package:feverdream_frontend/models/chat/event_type.dart';
import 'package:feverdream_frontend/models/fever/last_week_fever.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> saveChildReportAsPdf(
  Child child,
  List<ChildEvent> events, {
  LastWeekFever? lastWeekFever,
  required int feverDays,
  required int seizures,
  required int medicationDoses,
}) async {
  final doc = pw.Document();
  final now = DateTime.now();
  final dateFmt = DateFormat('dd MMM yyyy, HH:mm');
  final dayFmt = DateFormat('EEE');
  final tempUnit = TemperatureUnitNotifier.instance;

  final sorted = [...events]
    ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  // ── Last-week temperature stats (from backend) ────────────────────────────
  final double? minTemp = lastWeekFever?.minTemp;
  final double? maxTemp = lastWeekFever?.maxTemp;

  // ── Seizures per day (last 7 days) ───────────────────────────────────────
  // day 0 = 6 days ago, day 6 = today
  final seizureCounts = List<int>.filled(7, 0);
  final dayLabels = List<String>.generate(7, (i) {
    final d = now.subtract(Duration(days: 6 - i));
    return dayFmt.format(d);
  });
  for (final e in events) {
    if (e.eventType != EventType.seizure) continue;
    final diff = now.difference(e.occurredAt).inDays;
    if (diff < 0 || diff > 6) continue;
    seizureCounts[6 - diff]++;
  }
  final maxSeizures =
      seizureCounts.reduce((a, b) => a > b ? a : b).clamp(1, 999);

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (ctx) => [
        pw.Text(
          'Child Health Report',
          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          'Generated: ${dateFmt.format(now)}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.SizedBox(height: 20),

        // ── Child Information ──────────────────────────────────────────────
        pw.Text(
          'Child Information',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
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
            if (child.medicalHistory != null && child.medicalHistory!.isNotEmpty)
              _pdfRow('Medical History', child.medicalHistory!),
          ],
        ),
        pw.SizedBox(height: 20),

        // ── Last Week's Statistics ─────────────────────────────────────────
        pw.Text(
          "Last Week's Statistics",
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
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
            if (minTemp != null)
              _pdfRow('Min Fever Temp', tempUnit.format(minTemp)),
            if (maxTemp != null)
              _pdfRow('Max Fever Temp', tempUnit.format(maxTemp)),
          ],
        ),
        pw.SizedBox(height: 20),

        // ── Seizures per Day (bar chart) ───────────────────────────────────
        pw.Text(
          'Seizures per Day (Last 7 Days)',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.SizedBox(
          height: 140,
          child: pw.Chart(
            grid: pw.CartesianGrid(
              xAxis: pw.FixedAxis(
                List.generate(7, (i) => i.toDouble()),
                ticks: false,
                divisions: false,
                buildLabel: (v) => pw.Text(
                  dayLabels[v.toInt()],
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ),
              yAxis: pw.FixedAxis(
                List.generate(maxSeizures + 1, (i) => i.toDouble()),
                ticks: true,
                divisions: true,
                buildLabel: (v) => pw.Text(
                  '${v.toInt()}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ),
            ),
            datasets: [
              pw.BarDataSet(
                color: PdfColors.blue300,
                width: 20,
                offset: 0,
                data: List.generate(
                  7,
                  (i) => pw.PointChartValue(
                    i.toDouble(),
                    seizureCounts[i].toDouble(),
                  ),
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 20),

        // ── Event History ──────────────────────────────────────────────────
        pw.Text(
          'Event History',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        if (sorted.isEmpty)
          pw.Text('No events recorded.', style: const pw.TextStyle(fontSize: 11))
        else
          ...sorted.map((e) => _buildPdfEventRow(e, dateFmt, tempUnit)),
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
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
      ),
    ],
  );
}

pw.Widget _buildPdfEventRow(
    ChildEvent e, DateFormat fmt, TemperatureUnitNotifier tempUnit) {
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
      detail = [durStr, e.description ?? ''].where((s) => s.isNotEmpty).join(' – ');
      break;
    default:
      detail = [
        if (e.temperature != null) tempUnit.format(e.temperature!),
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
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(dateLabel, style: const pw.TextStyle(fontSize: 10)),
              if (detail.isNotEmpty)
                pw.Text(detail, style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ],
    ),
  );
}
