import "package:flutter/material.dart";

/// ----------------------------------------------
/// Kleine helper‑widgets
/// ----------------------------------------------
class RangeChip extends StatelessWidget {
  final String label;
  final bool selected;

  const RangeChip({super.key, required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: selected ? Colors.orange : Colors.white70,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        fontSize: 12,
      ),
    );
  }
}