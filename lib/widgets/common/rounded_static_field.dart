import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class RoundedStaticField extends StatelessWidget {
  final String text;

  const RoundedStaticField({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      height: 44,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        text,
        style: TextStyle(color: c.textSecondary, fontSize: 13),
      ),
    );
  }
}
