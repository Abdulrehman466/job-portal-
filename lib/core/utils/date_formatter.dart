import 'package:intl/intl.dart';

/// Centralized date/time formatting helpers used in job cards, applications,
/// and notification timestamps.
class DateFormatter {
  DateFormatter._();

  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String shortDate(DateTime date) => DateFormat('MMM d, yyyy').format(date);
  static String monthDay(DateTime date) => DateFormat('MMM d').format(date);
}
