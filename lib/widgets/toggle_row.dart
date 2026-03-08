import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const ToggleRow({super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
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
        Switch(
          value: value,
          activeThumbColor: c.toggleThumb,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
