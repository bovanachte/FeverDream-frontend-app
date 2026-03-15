import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AccountCircle extends StatelessWidget {
  final String initials;
  final Color color;

  const AccountCircle({super.key, required this.initials, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: c.onAccent,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
