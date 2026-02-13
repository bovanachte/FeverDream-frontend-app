import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class PlacementChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const PlacementChip({super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bg = selected ? c.buttonBlue : c.cardBackground;
    final textColor = selected ? Colors.black : c.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(color: textColor, fontSize: 12),
        ),
      ),
    );
  }
}
