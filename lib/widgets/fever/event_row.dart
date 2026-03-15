import 'package:feverdream_frontend/models/child/child_event.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventRow extends StatelessWidget {
  final ChildEvent event;

  const EventRow({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final e = event;
    final type = e.type;
    final now = DateTime.now();
    final at = e.occurredAt;
    final isToday = at.year == now.year && at.month == now.month && at.day == now.day;
    final timeLabel = isToday
        ? DateFormat('HH:mm').format(at)
        : DateFormat('d MMM, HH:mm').format(at);

    IconData icon;
    Color color;
    String label;
    String? sublabel;

    if (type == 'medication') {
      icon = Icons.medication_liquid_outlined;
      color = c.buttonPink;
      final parts = [
        if (e.medicationName != null) e.medicationName!,
        if (e.medicationDose != null) '${e.medicationDose} mg',
      ];
      label = parts.isNotEmpty ? parts.join(' · ') : 'Medication';
      sublabel = e.description?.isNotEmpty == true ? e.description : null;
    } else if (type == 'seizure') {
      icon = Icons.bolt_rounded;
      color = c.errorRed;
      label = 'Seizure';
      sublabel = e.description?.isNotEmpty == true ? e.description : null;
    } else {
      icon = Icons.sticky_note_2_outlined;
      color = c.buttonBlue;
      label = e.description?.isNotEmpty == true ? e.description! : 'Note';
      sublabel = null;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: c.cardBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(color: c.textPrimary, fontSize: 13),
                ),
                if (sublabel != null)
                  Text(
                    sublabel,
                    style: TextStyle(color: c.textSecondary, fontSize: 11),
                  ),
              ],
            ),
          ),
          Text(
            timeLabel,
            style: TextStyle(color: c.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
