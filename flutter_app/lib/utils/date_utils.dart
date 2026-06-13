class AppDateUtils {
  static String formatDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}-${_padZero(date.month)}-${_padZero(date.day)} ${_padZero(date.hour)}:${_padZero(date.minute)}';
    } catch (e) {
      return dateStr;
    }
  }

  static String formatDateShort(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${_padZero(date.month)}-${_padZero(date.day)}';
    } catch (e) {
      return dateStr;
    }
  }

  static String formatTime(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${_padZero(date.hour)}:${_padZero(date.minute)}';
    } catch (e) {
      return dateStr;
    }
  }

  static String _padZero(int number) {
    return number.toString().padLeft(2, '0');
  }
}
