import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class LabeledField extends StatelessWidget {
  final String label;
  final String trailingText;
  final VoidCallback onTap;

  const LabeledField({super.key,
    required this.label,
    required this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: c.scaffoldBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: c.inputBorder,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                trailingText,
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
