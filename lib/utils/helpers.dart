import 'package:intl/intl.dart';

class Helpers {
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
  }

  static String formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return formatDate(date);
  }

  static String getFileTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return 'PDF Document';
      case 'doc':
        return 'Word Document';
      case 'image':
        return 'Image File';
      default:
        return 'Other File';
    }
  }

  static final List<String> fileTypes = ['PDF', 'DOC', 'Image', 'Other'];

  static final List<String> filterTypes = ['All', 'PDF', 'DOC', 'Image', 'Other'];

  static final List<String> shareFilters = ['All', 'Shared', 'Personal'];
}
