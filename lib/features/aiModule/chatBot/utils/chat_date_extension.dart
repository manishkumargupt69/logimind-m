import 'package:intl/intl.dart';

extension ChatDateX on DateTime {
  String toChatHeaderString() {
    final localDate = toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final itemDate = DateTime(localDate.year, localDate.month, localDate.day);

    if (itemDate == today) return 'Today';
    if (itemDate == yesterday) return 'Yesterday';
    return DateFormat('d MMMM yy').format(localDate);
  }
}
