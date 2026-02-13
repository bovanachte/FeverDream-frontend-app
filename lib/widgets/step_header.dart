import "package:flutter/material.dart";

class StepHeader extends StatelessWidget {
  final String number;
  final String title;

  const StepHeader({super.key, required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          number,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        const Icon(Icons.check_circle,
            color: Color(0xFFFFC1E5), size: 16),
      ],
    );
  }
}