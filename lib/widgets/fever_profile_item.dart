import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

class FeverProfileItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const FeverProfileItem({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFFF8EC3), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: c.textPrimary, fontSize: 13)),
        ),
      ],
    );
  }
}
