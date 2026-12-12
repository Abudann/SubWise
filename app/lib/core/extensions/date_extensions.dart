import 'package:intl/intl.dart';

/// Extension methods on [DateTime] for consistent localized display formatting.
extension DateExtensions on DateTime {
  /// Formats a full date (e.g. `"Dec 12, 2026"` in EN or `"12 Desember 2026"`
  /// in ID).
  String toDisplayDate({String locale = 'id_ID'}) {
    if (locale.startsWith('en')) {
      return DateFormat('MMM d, yyyy', 'en_US').format(this);
    }
    return DateFormat('d MMMM yyyy', 'id_ID').format(this);
  }

  /// Alias for [toDisplayDate].
  String toFormattedDate({String locale = 'id_ID'}) =>
      toDisplayDate(locale: locale);

  /// Formats a compact date (e.g. `"Dec 12"` in EN or `"12 Des"` in ID).
  String toShortDate({String locale = 'id_ID'}) {
    if (locale.startsWith('en')) {
      return DateFormat('MMM d', 'en_US').format(this);
    }
    return DateFormat('d MMM', 'id_ID').format(this);
  }

  /// Formats header day + date (e.g. `"Saturday, Dec 12"` or
  /// `"Sabtu, 12 Desember"`).
  String toHeaderDate({String locale = 'id_ID'}) {
    if (locale.startsWith('en')) {
      return DateFormat('EEEE, MMM d', 'en_US').format(this);
    }
    return DateFormat('EEEE, d MMMM', 'id_ID').format(this);
  }

  /// Hitung sisa hari dari sekarang. Negatif = sudah lewat.
  int get daysFromNow {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(year, month, day);
    return target.difference(today).inDays;
  }

  /// Label relatif: "Hari ini", "Besok", "3 hari lagi", "2 hari lalu"
  String toRelativeLabel({String locale = 'id_ID'}) {
    final days = daysFromNow;
    if (locale.startsWith('en')) {
      if (days == 0) return 'Today';
      if (days == 1) return 'Tomorrow';
      if (days == -1) return 'Yesterday';
      if (days > 1) return 'in $days days';
      return '${days.abs()} days ago';
    }
    if (days == 0) return 'Hari ini';
    if (days == 1) return 'Besok';
    if (days == -1) return 'Kemarin';
    if (days > 1) return '$days hari lagi';
    return '${days.abs()} hari lalu';
  }
}
