import "package:feverdream_frontend/theme/app_colors.dart";
import "package:flutter/material.dart";

class BulletText extends StatelessWidget {
  final String text;

  const BulletText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "• ",
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
