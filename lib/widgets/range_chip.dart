import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

/// ----------------------------------------------
/// Kleine helper‑widgets
/// ----------------------------------------------
class RangeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const RangeChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.orange.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.orange : c.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
