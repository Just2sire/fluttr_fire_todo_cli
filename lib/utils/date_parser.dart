DateTime? parseShortDate(String input, {DateTime? referenceDate}) {
  final clean = input.trim();
  if (clean.isEmpty) return null;

  final parts = clean.split(RegExp(r'[/.-]'));
  if (parts.length != 2) return null;

  final day = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);

  if (day == null || month == null) return null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;

  final now = referenceDate ?? DateTime.now();
  final currentYear = now.year;

  try {
    var candidate = DateTime(currentYear, month, day);
    // Verify valid date (e.g. avoid 31/02)
    if (candidate.month != month || candidate.day != day) {
      return null;
    }

    final today = DateTime(now.year, now.month, now.day);
    if (candidate.isBefore(today)) {
      candidate = DateTime(currentYear + 1, month, day);
    }
    return candidate;
  } catch (_) {
    return null;
  }
}
