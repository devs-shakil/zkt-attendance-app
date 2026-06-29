extension DateTimeFormatting on DateTime {
  String get isoShort => toIso8601String().replaceAll('T', ' ').substring(0, 19);

  String get dateShort => '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  String get timeShort => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}';

  String get dateTimeShort => '$dateShort $timeShort';
}

extension StringExtensions on String {
  String nullTerminated() => split('\x00').first.trim();
}
