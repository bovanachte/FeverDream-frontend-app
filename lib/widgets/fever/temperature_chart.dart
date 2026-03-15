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
const double _chartMinY = 35.0;

Color _barColor(double temp, AppColors c) {
  if (temp >= _thresholdFever) return c.errorRed;
  if (temp >= _thresholdAttention) return Colors.orange;
  return c.successGreen;
}

// ─────────────────────────────────────────────────────────────────────────────
// Data bucketing
// ─────────────────────────────────────────────────────────────────────────────

int _bucketMinutes(int rangeHours) {
  if (rangeHours >= 168) return 360; // 6 h → ~28 bars
  if (rangeHours >= 72) return 180;  // 3 h → ~24 bars
  if (rangeHours >= 24) return 60;   // 1 h → 24 bars
  if (rangeHours >= 6) return 30;    // 30 min → 12 bars
  return 5;                          // 5 min → ~12 bars
}

class _Bar {
  final int index;
  final DateTime bucketStart;
  final double maxTemp;
  const _Bar(this.index, this.bucketStart, this.maxTemp);
}

List<_Bar> _bucketData(List<TemperatureReading> readings, int rangeHours) {
  if (readings.isEmpty) return [];

  final bucketMs = _bucketMinutes(rangeHours) * 60 * 1000;
  final cutoff =
      DateTime.now().subtract(Duration(hours: rangeHours));

  final Map<int, List<double>> map = {};
  for (final r in readings) {
    if (r.recordedAt.isBefore(cutoff)) continue;
    final idx = r.recordedAt.millisecondsSinceEpoch ~/ bucketMs;
    map.putIfAbsent(idx, () => []).add(r.value);
  }

  if (map.isEmpty) return [];

  final sorted = map.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return sorted.asMap().entries.map((e) {
    final barIdx = e.key;
    final bucketIdx = e.value.key;
    final values = e.value.value;
    final max = values.reduce((a, b) => a > b ? a : b);
    final start =
        DateTime.fromMillisecondsSinceEpoch(bucketIdx * bucketMs);
    return _Bar(barIdx, start, max);
  }).toList();
}

// ─────────────────────────────────────────────────────────────────────────────
// Bar chart builder (shared between card and full-screen)
// ─────────────────────────────────────────────────────────────────────────────

Widget _buildBarChart({
  required List<_Bar> bars,
  required int rangeHours,
  required AppColors c,
  TemperatureUnitNotifier? unitNotifier,
  double barWidth = 10,
  bool showAllLabels = false,
}) {
  final unitFmt = unitNotifier ?? TemperatureUnitNotifier.instance;
  if (bars.isEmpty) {
    return Center(
      child: Text('No data for this period',
          style: TextStyle(color: c.textSecondary, fontSize: 13)),
    );
  }

  final maxTemp = bars.map((b) => b.maxTemp).reduce((a, b) => a > b ? a : b);
  final maxY = (maxTemp + 0.5).ceilToDouble().clamp(39.0, 44.0);

  // Show roughly 6 x-axis labels.
  final labelEvery = ((bars.length / 6).ceil()).clamp(1, bars.length);

  String labelFor(DateTime dt) {
    if (rangeHours >= 72) return DateFormat('E\nHH:mm').format(dt);
    return DateFormat('HH:mm').format(dt);
  }

  return BarChart(
    BarChartData(
      minY: _chartMinY,
      maxY: maxY,
      barGroups: bars.map((b) {
        return BarChartGroupData(
          x: b.index,
          barRods: [
            BarChartRodData(
              fromY: _chartMinY,
              toY: b.maxTemp,
              color: _barColor(b.maxTemp, c),
              width: barWidth,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(3)),
            ),
          ],
        );
      }).toList(),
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
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: 1,
            getTitlesWidget: (value, meta) {
              if (value == meta.min || value == meta.max) {
                return const SizedBox.shrink();
              }
              return Text(
                value.toStringAsFixed(0),
                style:
                    TextStyle(color: c.textTertiary, fontSize: 10),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: rangeHours >= 72 ? 32 : 22,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx < 0 || idx >= bars.length) {
                return const SizedBox.shrink();
              }
              if (!showAllLabels && idx % labelEvery != 0) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  labelFor(bars[idx].bucketStart),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: c.textTertiary, fontSize: 8),
                ),
              );
            },
          ),
        ),
      ),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => c.cardBackground,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final bar = bars[group.x];
            return BarTooltipItem(
              '${DateFormat('E d MMM, HH:mm').format(bar.bucketStart)}\n',
              TextStyle(
                  color: c.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.normal),
              children: [
                TextSpan(
                  text: unitFmt.format(rod.toY),
                  style: TextStyle(
                    color: _barColor(rod.toY, c),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
    duration: const Duration(milliseconds: 300),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Legend
// ─────────────────────────────────────────────────────────────────────────────

class _Legend extends StatelessWidget {
  final AppColors c;
  const _Legend({required this.c});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(c.successGreen), const SizedBox(width: 4),
        Text('Normal', style: TextStyle(color: c.textTertiary, fontSize: 10)),
        const SizedBox(width: 12),
        _dot(Colors.orange), const SizedBox(width: 4),
        Text('Attention', style: TextStyle(color: c.textTertiary, fontSize: 10)),
        const SizedBox(width: 12),
        _dot(c.errorRed), const SizedBox(width: 4),
        Text('Fever', style: TextStyle(color: c.textTertiary, fontSize: 10)),
      ],
    );
  }

  Widget _dot(Color color) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? c.buttonBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              opt.label,
              style: TextStyle(
                color: selected ? c.onAccent : c.textSecondary,
                fontSize: 12,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.normal,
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
    final bars = _bucketData(readings, selectedRangeHours);
    final barWidth = _barWidthFor(bars.length);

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
                  child: Icon(Icons.fullscreen,
                      size: 22, color: c.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: _buildBarChart(
              bars: bars,
              rangeHours: selectedRangeHours,
              c: c,
              unitNotifier: TemperatureUnitNotifier.instance,
              barWidth: barWidth,
            ),
          ),
          const SizedBox(height: 10),
          _Legend(c: c),
        ],
      ),
    );
  }

  static double _barWidthFor(int count) {
    if (count <= 12) return 16;
    if (count <= 24) return 10;
    return 7;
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

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bars = _bucketData(widget.readings, _rangeHours);
    // Wider bars in full screen since there's more vertical space.
    final barWidth = bars.length <= 12
        ? 22.0
        : bars.length <= 24
            ? 14.0
            : 9.0;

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
            onPressed: () =>
                _tc.value = Matrix4.identity(),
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: c.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _RangeSelector(
                  selectedHours: _rangeHours,
                  onChanged: (h) =>
                      setState(() {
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
                  padding:
                      const EdgeInsets.fromLTRB(12, 16, 16, 12),
                  decoration: BoxDecoration(
                    color: c.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onDoubleTap: () =>
                              _tc.value = Matrix4.identity(),
                          child: InteractiveViewer(
                            transformationController: _tc,
                            minScale: 0.8,
                            maxScale: 6.0,
                            boundaryMargin:
                                const EdgeInsets.all(40),
                            child: _buildBarChart(
                              bars: bars,
                              rangeHours: _rangeHours,
                              c: c,
                              unitNotifier: TemperatureUnitNotifier.instance,
                              barWidth: barWidth,
                              showAllLabels: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _Legend(c: c),
                      const SizedBox(height: 4),
                      Text(
                        'Pinch to zoom · double-tap to reset',
                        style: TextStyle(
                            color: c.textTertiary, fontSize: 10),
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
