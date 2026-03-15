import "package:feverdream_frontend/theme/app_colors.dart";
import "package:feverdream_frontend/theme/temperature_unit_notifier.dart";
import "package:flutter/material.dart";
class PatientCard extends StatelessWidget {
  final String name;
  final String lastUpdated;
  final double? temperature;
  final IconData trendIcon;
  final bool isSelected;

  const PatientCard({
    super.key,
    required this.name,
    required this.lastUpdated,
    required this.temperature,
    required this.trendIcon,
    this.isSelected = false,
  });

  bool get _hasReading => temperature != null && temperature! > 0;

  /// Determine the circle gradient based on temperature thresholds
  LinearGradient _getTemperatureGradient() {
    if (!_hasReading) {
      // No data - Grey
      return const LinearGradient(
        colors: [Color(0xFFB0B0B0), Color(0xFF888888)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    final t = temperature!;
    if (t >= 38.5) {
      // High fever: above 38.5 °C - Red
      return const LinearGradient(
        colors: [Color(0xFFFF4444), Color(0xFFCC0000)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (t >= 38.0) {
      // Fever: above 38 °C - Orange/Red
      return const LinearGradient(
        colors: [Color(0xFFFF6B4A), Color(0xFFFF4444)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (t >= 37.5) {
      // Attention: rising and above 37.5 °C - Yellow/Orange
      return const LinearGradient(
        colors: [Color(0xFFFFAA44), Color(0xFFFF8844)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (t < 35.0) {
      // Low temperature: below 35 °C - Blue
      return const LinearGradient(
        colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      // Normal range - Green
      return const LinearGradient(
        colors: [Color(0xFF7ED957), Color(0xFF5FB83D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final cardColor = isSelected ? c.selectedCardBackground : c.cardBackground;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: c.selectedBorder, width: 1.5)
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lastUpdated,
                style: TextStyle(
                  color: c.textTertiary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Spacer(),
          ValueListenableBuilder<String>(
            valueListenable: TemperatureUnitNotifier.instance,
            builder: (_, _, _) => Text(
              _hasReading
                  ? TemperatureUnitNotifier.instance.format(temperature!)
                  : '--',
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _getTemperatureGradient(),
            ),
            child: Icon(
              trendIcon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}
