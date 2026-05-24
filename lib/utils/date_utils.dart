import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final _displayFormat = DateFormat('MMM d, yyyy');
  static final _inputFormat   = DateFormat('yyyy-MM-dd');

  static String formatDisplay(DateTime date) => _displayFormat.format(date);

  static String formatInput(DateTime date) => _inputFormat.format(date);

  static DateTime? parseInput(String raw) {
    try {
      return _inputFormat.parse(raw);
    } catch (_) {
      return null;
    }
  }

  static String timeAgo(DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7)  return '${days}d ago';
    if (days < 30) return '${(days / 7).floor()}w ago';
    return formatDisplay(date);
  }
}
