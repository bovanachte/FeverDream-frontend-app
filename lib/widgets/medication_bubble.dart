import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class MedicationBubble extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const MedicationBubble({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bg = selected ? c.buttonBlue : c.medicationBubble;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
