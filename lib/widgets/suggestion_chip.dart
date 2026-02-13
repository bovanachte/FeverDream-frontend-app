import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class SuggestionChip extends StatelessWidget {
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const SuggestionChip({super.key,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bg = color ?? c.buttonBlue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
