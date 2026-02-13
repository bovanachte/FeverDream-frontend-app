import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class ChildTag extends StatelessWidget {
  final String label;

  const ChildTag({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.buttonPink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 11,
        ),
      ),
    );
  }
}
