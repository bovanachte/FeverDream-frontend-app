/// Returns a formatted age label
String calculateAge(String? dateOfBirth) {
  if (dateOfBirth == null) return 'Age: –';
  try {
    final dob = DateTime.parse(dateOfBirth);
    final now = DateTime.now();
    int years = now.year - dob.year;
    final hasBirthday = (now.month > dob.month) ||
        (now.month == dob.month && now.day >= dob.day);
    if (!hasBirthday) years--;
    if (years < 0) years = 0;
    return 'Age: $years years';
  } catch (_) {
    return 'Age: –';
  }
}

/// Returns up to two uppercase initials from a full name
String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.take(2).map((e) => e.isEmpty ? '' : e[0].toUpperCase()).join();
}
