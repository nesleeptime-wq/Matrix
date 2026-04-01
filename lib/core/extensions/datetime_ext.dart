import 'package:intl/intl.dart';

extension DateTimeExt on DateTime {
  String get timeOnly => DateFormat.Hm().format(this);
  String get dateOnly => DateFormat.yMMMd().format(this);

  String get chatListTimestamp {
    final now = DateTime.now();
    final diff = now.difference(this);
    if (diff.inDays == 0 && now.day == day) return timeOnly;
    if (diff.inDays == 1 || (diff.inDays == 0 && now.day != day)) {
      return 'Вчера';
    }
    if (diff.inDays < 7) return DateFormat.E().format(this);
    if (year == now.year) return DateFormat.MMMd().format(this);
    return DateFormat.yMMMd().format(this);
  }

  String get messageDateSeparator {
    final now = DateTime.now();
    final diff = now.difference(this);
    if (diff.inDays == 0 && now.day == day) return 'Сегодня';
    if (diff.inDays == 1 || (diff.inDays == 0 && now.day != day)) {
      return 'Вчера';
    }
    if (diff.inDays < 7) return DateFormat.EEEE().format(this);
    if (year == now.year) return DateFormat.MMMEd().format(this);
    return DateFormat.yMMMEd().format(this);
  }

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
