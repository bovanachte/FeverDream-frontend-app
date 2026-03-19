import 'package:feverdream_frontend/models/sensor/temperature_reading.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Range options
// ─────────────────────────────────────────────────────────────────────────────

const _rangeOptions = [
  (label: '1 h', hours: 1),
  (label: '6 h', hours: 6),
  (label: '24 h', hours: 24),
  (label: '3 d', hours: 72),
  (label: '1 week', hours: 168),
];

// ─────────────────────────────────────────────────────────────────────────────
// Fever severity thresholds
// ─────────────────────────────────────────────────────────────────────────────

const double _thresholdAttention = 37.5;
const double _thresholdFever = 38.5;

// ─────────────────────────────────────────────────────────────────────────────
// Line chart builder (shared between card and full-screen)
// ─────────────────────────────────────────────────────────────────────────────

Widget _buildLineChart({
  required List<TemperatureReading> readings,
  required int rangeHours,
  required AppColors c,
  TemperatureUnitNotifier? unitNotifier,
}) {
  final unitFmt = unitNotifier ?? TemperatureUnitNotifier.instance;
  final hasData = readings.isNotEmpty;

  final first = hasData ? readings.first.recordedAt : DateTime.now();
  final spots = hasData
      ? readings.map((r) {
          final hours = r.recordedAt.difference(first).inMinutes / 60.0;
          return FlSpot(hours, r.value);
        }).toList()
      : <FlSpot>[];

  final maxHours = hasData ? spots.last.x : 1.0;
  final temps = hasData ? readings.map((r) => r.value) : <double>[];
  final minY = hasData
      ? (temps.reduce((a, b) => a < b ? a : b) - 0.5).floorToDouble()
      : 35.0;
  final maxY = hasData
      ? (temps.reduce((a, b) => a > b ? a : b) + 0.5).ceilToDouble().clamp(39.0, 44.0)
      : 42.0;
  final xInterval = maxHours > 12 ? 6.0 : maxHours > 4 ? 2.0 : 1.0;

  String formatLabel(DateTime dt) {
    if (rangeHours >= 72) return DateFormat('E\nHH:mm').format(dt);
    return DateFormat('HH:mm').format(dt);
  }

  return Stack(
    alignment: Alignment.center,
    children: [
      LineChart(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        LineChartData(
          minX: 0,
          maxX: maxHours > 0 ? maxHours : 1,
          minY: minY,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.3,
              color: c.buttonBlue,
              barWidth: 2,
              dotData: FlDotData(show: spots.length <= 30),
              belowBarData: BarAreaData(
                show: true,
                color: c.buttonBlue.withValues(alpha: 0.08),
              ),
            ),
          ],
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: _thresholdAttention,
                color: Colors.orange.withValues(alpha: 0.6),
                strokeWidth: 1,
                dashArray: [4, 4],
                label: HorizontalLineLabel(
                  show: true,
                  labelResolver: (_) => '37.5°',
                  style: const TextStyle(color: Colors.orange, fontSize: 9),
                  alignment: Alignment.topRight,
                ),
              ),
              HorizontalLine(
                y: _thresholdFever,
                color: c.errorRed.withValues(alpha: 0.6),
                strokeWidth: 1,
                dashArray: [4, 4],
                label: HorizontalLineLabel(
                  show: true,
                  labelResolver: (_) => '38.5°',
                  style: TextStyle(color: c.errorRed, fontSize: 9),
                  alignment: Alignment.topRight,
                ),
              ),
            ],
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (_) => FlLine(
              color: c.textTertiary.withValues(alpha: 0.15),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.cardBackground,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final dt = first.add(
                    Duration(minutes: (spot.x * 60).round()),
                  );
                  return LineTooltipItem(
                    '${DateFormat('E d MMM, HH:mm').format(dt)}\n',
                    TextStyle(
                      color: c.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                    ),
                    children: [
                      TextSpan(
                        text: unitFmt.format(spot.y),
                        style: TextStyle(
                          color: c.buttonBlue,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (value == meta.max || value == meta.min) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    value.toStringAsFixed(0),
                    style: TextStyle(color: c.textTertiary, fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: hasData,
                reservedSize: rangeHours >= 72 ? 32 : 22,
                interval: xInterval,
                getTitlesWidget: (value, meta) {
                  final dt = first.add(
                    Duration(minutes: (value * 60).round()),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      formatLabel(dt),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textTertiary, fontSize: 9),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
      if (!hasData)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: c.cardBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'No data for this period',
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
        ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Range selector (shared)
// ─────────────────────────────────────────────────────────────────────────────

class _RangeSelector extends StatelessWidget {
  final int selectedHours;
  final ValueChanged<int> onChanged;
  final AppColors c;
  final MainAxisAlignment alignment;

  const _RangeSelector({
    required this.selectedHours,
    required this.onChanged,
    required this.c,
    this.alignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      children: _rangeOptions.map((opt) {
        final selected = opt.hours == selectedHours;
        return GestureDetector(
          onTap: () => onChanged(opt.hours),
          child: Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? c.buttonBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              opt.label,
              style: TextStyle(
                color: selected ? c.onAccent : c.textSecondary,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Public card widget
// ─────────────────────────────────────────────────────────────────────────────

class TemperatureChart extends StatelessWidget {
  final List<TemperatureReading> readings;
  final int selectedRangeHours;
  final ValueChanged<int> onRangeChanged;

  const TemperatureChart({
    super.key,
    required this.readings,
    required this.selectedRangeHours,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Range selector + expand button
          Row(
            children: [
              Expanded(
                child: _RangeSelector(
                  selectedHours: selectedRangeHours,
                  onChanged: onRangeChanged,
                  c: c,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => _FullScreenChartPage(
                      readings: readings,
                      initialRangeHours: selectedRangeHours,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(Icons.fullscreen, size: 22, color: c.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: _buildLineChart(
              readings: readings,
              rangeHours: selectedRangeHours,
              c: c,
              unitNotifier: TemperatureUnitNotifier.instance,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full-screen chart page
// ─────────────────────────────────────────────────────────────────────────────

class _FullScreenChartPage extends StatefulWidget {
  final List<TemperatureReading> readings;
  final int initialRangeHours;

  const _FullScreenChartPage({
    required this.readings,
    required this.initialRangeHours,
  });

  @override
  State<_FullScreenChartPage> createState() => _FullScreenChartPageState();
}

class _FullScreenChartPageState extends State<_FullScreenChartPage> {
  late int _rangeHours;
  final TransformationController _tc = TransformationController();

  @override
  void initState() {
    super.initState();
    _rangeHours = widget.initialRangeHours;
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  List<TemperatureReading> get _visibleReadings {
    if (widget.readings.isEmpty) return [];
    final cutoff = DateTime.now().subtract(Duration(hours: _rangeHours));
    return widget.readings.where((r) => r.recordedAt.isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: c.headerBackground,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: c.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Temperature Chart',
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.zoom_out_map, color: c.textPrimary),
            tooltip: 'Reset zoom',
            onPressed: () => _tc.value = Matrix4.identity(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Range selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: c.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _RangeSelector(
                  selectedHours: _rangeHours,
                  onChanged: (h) => setState(() {
                    _rangeHours = h;
                    _tc.value = Matrix4.identity();
                  }),
                  c: c,
                  alignment: MainAxisAlignment.spaceEvenly,
                ),
              ),

              const SizedBox(height: 16),

              // Chart
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
                  decoration: BoxDecoration(
                    color: c.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onDoubleTap: () => _tc.value = Matrix4.identity(),
                          child: InteractiveViewer(
                            transformationController: _tc,
                            minScale: 0.8,
                            maxScale: 6.0,
                            boundaryMargin: const EdgeInsets.all(40),
                            child: _buildLineChart(
                              readings: _visibleReadings,
                              rangeHours: _rangeHours,
                              c: c,
                              unitNotifier: TemperatureUnitNotifier.instance,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pinch to zoom · double-tap to reset',
                        style: TextStyle(color: c.textTertiary, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
