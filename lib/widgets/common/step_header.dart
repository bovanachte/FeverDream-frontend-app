import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class StepHeader extends StatelessWidget {
  final String number;
  final String title;

  const StepHeader({super.key, required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      children: [
        Text(
          number,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Icon(Icons.check_circle,
            color: c.buttonPink, size: 16),
      ],
    );
  }
}
