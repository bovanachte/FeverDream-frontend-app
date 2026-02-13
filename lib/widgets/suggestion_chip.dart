import "package:flutter/material.dart";

class SuggestionChip extends StatelessWidget {
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const SuggestionChip({super.key, 
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? const Color(0xFF8EC3FF);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}