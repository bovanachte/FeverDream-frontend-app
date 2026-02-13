import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class RoundedField extends StatelessWidget {
  final TextEditingController controller;
  final int minLines;
  final int maxLines;

  const RoundedField({
    super.key,
    required this.controller,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      style: TextStyle(color: c.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: c.cardBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: c.accentPink, width: 1),
        ),
      ),
    );
  }
}
