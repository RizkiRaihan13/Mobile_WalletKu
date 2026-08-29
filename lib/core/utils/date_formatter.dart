import 'package:intl/intl.dart';

class DateFormatter {
  static String formatFull(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }

  static String formatMedium(DateTime date) {
    return DateFormat('d MMM yyyy', 'id_ID').format(date);
  }

  static String formatShort(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    final difference = today.difference(target).inDays;

    if (difference == 0) {
      return 'Hari Ini';
    } else if (difference == 1) {
      return 'Kemarin';
    } else if (difference == -1) {
      return 'Besok';
    } else if (difference > 1 && difference < 7) {
      return '$difference hari yang lalu';
    } else {
      return DateFormat('d MMM yyyy', 'id_ID').format(date);
    }
  }

  static String formatGroupingHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    final difference = today.difference(target).inDays;

    if (difference == 0) {
      return 'Hari Ini • ${DateFormat('d MMM yyyy', 'id_ID').format(date)}';
    } else if (difference == 1) {
      return 'Kemarin • ${DateFormat('d MMM yyyy', 'id_ID').format(date)}';
    } else {
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
    }
  }
}
