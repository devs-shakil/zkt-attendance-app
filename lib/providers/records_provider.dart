import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_record.dart';
import 'device_provider.dart';

final dateRangeFilterProvider = StateProvider<({DateTime start, DateTime end})?>((ref) => null);

final searchQueryProvider = StateProvider<String>((ref) => '');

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
