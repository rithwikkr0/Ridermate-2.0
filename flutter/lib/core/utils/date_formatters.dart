import 'package:intl/intl.dart';

/// RiderMate 2.0 — Date & Time Formatters
/// Standardized unambiguous formatting (e.g., '3 Sep 2026') via intl
class DateFormatters {
  static final DateFormat standardDate = DateFormat('d MMM y');
  static final DateFormat standardDateTime = DateFormat('d MMM y, h:mm a');
  static final DateFormat standardDateShort = DateFormat('d MMM');

  /// Formats date to unambiguous '3 Sep 2026'
  static String formatDate(DateTime dt) {
    return standardDate.format(dt.toLocal());
  }

  /// Formats date and time to unambiguous '3 Sep 2026, 4:30 PM'
  static String formatDateTime(DateTime dt) {
    return standardDateTime.format(dt.toLocal());
  }

  /// Formats date to '3 Sep'
  static String formatDateShort(DateTime dt) {
    return standardDateShort.format(dt.toLocal());
  }

  /// Formats epoch ms timestamp to '3 Sep 2026, 4:30 PM'
  static String formatTimestamp(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
    return standardDateTime.format(dt);
  }

  /// Formats epoch ms timestamp to date '3 Sep 2026'
  static String formatDateTimestamp(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
    return standardDate.format(dt);
  }

  static String timeAgo(int ms) {
    final diff = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ms));
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
