import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:excel/excel.dart';
import '../models/attendance_record.dart';
import '../models/export_result.dart';
import '../core/logger.dart';
import '../core/exceptions.dart';

class ExcelService {
  static const headers = ['Name', 'Date/Time', 'CardNo'];

  static String dateTimeString(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final h = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    final s = d.second.toString().padLeft(2, '0');
    return '$d.year-$m-$day $h:$min:$s';
  }

  static String keyOf(AttendanceRecord r) => r.uniqueKey;

  static bool sameMonth(DateTime d, DateTime now) =>
      d.year == now.year && d.month == now.month;

  static String fileNameForMonth(DateTime now) =>
      'Attendance-${now.year}-${now.month.toString().padLeft(2, '0')}.xlsx';

  static Map<String, AttendanceRecord> readExisting(String filePath) {
    if (kIsWeb) return {};
    final file = File(filePath);
    if (!file.existsSync()) return {};

    final bytes = file.readAsBytesSync();
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables.keys.first;
    final table = excel.tables[sheet]!;

    final existing = <String, AttendanceRecord>{};

    for (int i = 1; i < table.rows.length; i++) {
      final row = table.rows[i];
      if (row.isEmpty) continue;

      final dateTimeValue = row[1]?.value;
      if (dateTimeValue == null) continue;

      final ts = DateTime.tryParse(dateTimeValue.toString());
      if (ts == null) continue;

      final rec = AttendanceRecord(
        deviceUserId: '',
        timestamp: ts,
        name: row[0]?.value?.toString() ?? '',
        cardNo: (row.length > 2 ? row[2]?.value?.toString() : '') ?? '',
      );
      existing[keyOf(rec)] = rec;
    }
    return existing;
  }

  static Future<ExportResult> exportToExcel({
    required List<AttendanceRecord> records,
    required String exportDir,
    DateTime? now,
  }) async {
    if (kIsWeb) {
      throw ExportException('Excel export is not available in web browsers. '
          'Use the native Windows app for file export.');
    }

    now ??= DateTime.now();
    final log = Logger();

    final dir = Directory(exportDir);
    if (!await dir.exists()) await dir.create(recursive: true);

    final filePath = '$exportDir${Platform.pathSeparator}${fileNameForMonth(now)}';
    log.info('Exporting to: $filePath');

    final monthRecords = records.where((r) => sameMonth(r.timestamp, now!)).toList();
    log.info('${monthRecords.length} record(s) belong to the current month.');

    final existing = readExisting(filePath);
    if (existing.isNotEmpty) {
      log.info('Found existing file with ${existing.length} record(s); merging.');
    }

    final seen = <String, AttendanceRecord>{};
    for (final rec in [...existing.values, ...monthRecords]) {
      seen[keyOf(rec)] = rec;
    }
    final merged = seen.values.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final added = merged.length - existing.length;
    log.info('Writing ${merged.length} record(s) ($added new) to $filePath.');

    final excel = Excel.createExcel();
    final sheet = excel['Attendance'];
    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    for (final r in merged) {
      sheet.appendRow([
        TextCellValue(r.name ?? ''),
        TextCellValue(dateTimeString(r.timestamp)),
        TextCellValue(r.cardNo ?? ''),
      ]);
    }

    final file = File(filePath);
    final bytes = excel.encode();
    if (bytes == null) throw ExportException('Failed to encode Excel file');
    await file.writeAsBytes(bytes);

    log.info('Export complete.');
    return ExportResult(
      filePath: filePath,
      total: merged.length,
      added: added,
      month: now,
    );
  }
}
