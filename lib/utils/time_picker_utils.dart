import 'package:flutter/material.dart';

/// Parses a "HH:mm" string into a [TimeOfDay].
TimeOfDay parseTimeOfDay(String s) {
  final parts = s.split(':');
  return TimeOfDay(
    hour: int.tryParse(parts[0]) ?? 0,
    minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
  );
}

/// Formats a [TimeOfDay] as "HH:mm".
String formatTimeOfDay(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Shows two time pickers (start + end) and returns the selected quiet-hours
/// string in "HH:mm - HH:mm" format, or null if the user cancelled.
Future<String?> pickQuietHours(
  BuildContext context, {
  required String currentValue,
}) async {
  final parts = currentValue.split(' - ');
  final startInitial = parts.length == 2
      ? parseTimeOfDay(parts[0])
      : const TimeOfDay(hour: 22, minute: 0);
  final endInitial = parts.length == 2
      ? parseTimeOfDay(parts[1])
      : const TimeOfDay(hour: 7, minute: 0);

  final start = await showTimePicker(
    context: context,
    initialTime: startInitial,
    helpText: 'Quiet hours start',
  );
  if (start == null || !context.mounted) return null;

  final end = await showTimePicker(
    context: context,
    initialTime: endInitial,
    helpText: 'Quiet hours end',
  );
  if (end == null) return null;

  return '${formatTimeOfDay(start)} - ${formatTimeOfDay(end)}';
}
