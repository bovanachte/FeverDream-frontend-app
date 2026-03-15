import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

class TwoColumnTextRow extends StatelessWidget {
  final String left;
  final String right;

  const TwoColumnTextRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
        Text(
          right,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
