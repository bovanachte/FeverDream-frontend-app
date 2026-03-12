import 'package:feverdream_frontend/models/temperature_reading.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const _rangeOptions = [
  (label: '1 h', hours: 1),
  (label: '6 h', hours: 6),
  (label: '24 h', hours: 24),
  (label: '3 d', hours: 72),
  (label: '1 week', hours: 168),
];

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
        ? (temps.reduce((a, b) => a > b ? a : b) + 0.5).ceilToDouble()
        : 42.0;

    // For a single reading, center it by spreading the axis symmetrically.
    final isSinglePoint = spots.length == 1;
    final halfRange = selectedRangeHours / 2.0;
    final xMin = isSinglePoint ? -halfRange : 0.0;
    final xMax = isSinglePoint ? halfRange : (maxHours > 0 ? maxHours : 1.0);

    // Scale label density and format to the selected range.
    final double xInterval;
    final String Function(double) xLabel;
    if (selectedRangeHours >= 168) {
      xInterval = 24.0;
      xLabel = (v) => DateFormat('E d').format(first.add(Duration(minutes: (v * 60).round())));
    } else if (selectedRangeHours >= 72) {
      xInterval = 12.0;
      xLabel = (v) => DateFormat('E HH:mm').format(first.add(Duration(minutes: (v * 60).round())));
    } else if (selectedRangeHours >= 24) {
      xInterval = 6.0;
      xLabel = (v) => DateFormat('HH:mm').format(first.add(Duration(minutes: (v * 60).round())));
    } else if (selectedRangeHours >= 6) {
      xInterval = 2.0;
      xLabel = (v) => DateFormat('HH:mm').format(first.add(Duration(minutes: (v * 60).round())));
    } else {
      xInterval = 1.0;
      xLabel = (v) => DateFormat('HH:mm').format(first.add(Duration(minutes: (v * 60).round())));
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: _rangeOptions.map((opt) {
              final selected = opt.hours == selectedRangeHours;
              return GestureDetector(
                onTap: () => onRangeChanged(opt.hours),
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
                      color: selected ? Colors.black : c.textSecondary,
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 180,
                child: LineChart(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  LineChartData(
                    minX: xMin,
                    maxX: xMax,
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
                          y: 37.5,
                          color: Colors.orange,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            labelResolver: (_) => "37.5°",
                            style: const TextStyle(color: Colors.orange, fontSize: 9),
                            alignment: Alignment.topRight,
                          ),
                        ),
                        HorizontalLine(
                          y: 38.5,
                          color: Colors.redAccent,
                          strokeWidth: 1,
                          dashArray: [4, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            labelResolver: (_) => "38.5°",
                            style: const TextStyle(color: Colors.redAccent, fontSize: 9),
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
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
                          reservedSize: 22,
                          interval: xInterval,
                          getTitlesWidget: (value, meta) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                xLabel(value),
                                style: TextStyle(color: c.textTertiary, fontSize: 9),
                              ),
                            );
                          },
                        ),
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
                    "No data for this period",
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
