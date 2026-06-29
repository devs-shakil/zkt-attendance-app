import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_record.dart';
import 'device_provider.dart';

class DateRangeFilter extends Notifier<({DateTime start, DateTime end})?> {
  @override
  ({DateTime start, DateTime end})? build() => null;
}

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';
}

final dateRangeFilterProvider = NotifierProvider<DateRangeFilter, ({DateTime start, DateTime end})?>(DateRangeFilter.new);

final searchQueryProvider = NotifierProvider<SearchQuery, String>(SearchQuery.new);

final filteredRecordsProvider = Provider<List<AttendanceRecord>>((ref) {
  final deviceState = ref.watch(deviceProvider);
  final dateRange = ref.watch(dateRangeFilterProvider);
  final query = ref.watch(searchQueryProvider);

  var records = deviceState.records;

  if (dateRange != null) {
    final endPlusOne = dateRange.end.add(const Duration(days: 1));
    records = records.where((r) =>
      r.timestamp.isAfter(dateRange.start.subtract(const Duration(seconds: 1))) &&
      r.timestamp.isBefore(endPlusOne)
    ).toList();
  }

  if (query.isNotEmpty) {
    final lower = query.toLowerCase();
    records = records.where((r) =>
      (r.name ?? '').toLowerCase().contains(lower) ||
      (r.cardNo ?? '').contains(lower)
    ).toList();
  }

  records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return records;
});
