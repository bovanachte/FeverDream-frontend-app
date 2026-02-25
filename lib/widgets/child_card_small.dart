import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';

class ChildCardSmall extends StatelessWidget {
  final String name;
  final String age;

  const ChildCardSmall({
    required this.name,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: c.inputFieldBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            age,
            style: const TextStyle(
              color: Color(0xFFFF8EC3),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}