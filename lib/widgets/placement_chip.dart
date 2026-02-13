import "package:flutter/material.dart";

class PlacementChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const PlacementChip({super.key, 
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF8EC3FF) : const Color(0xFF1E1E1E);
    final textColor = selected ? Colors.black : Colors.white70;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(color: textColor, fontSize: 12),
        ),
      ),
    );
  }
}