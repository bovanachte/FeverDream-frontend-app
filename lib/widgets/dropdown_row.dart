import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class DropdownRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const DropdownRow({super.key,
    required this.label,
    required this.value,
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
            Text(
              value,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: c.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
