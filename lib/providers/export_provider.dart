import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/export_result.dart';
import '../models/attendance_record.dart';
import '../services/excel_service.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import '../core/logger.dart';
import '../core/exceptions.dart';
import 'device_provider.dart';

class ExportState {
  final bool isExporting;
  final ExportResult? lastResult;
  final String? error;
  final List<Map<String, dynamic>> history;

  const ExportState({
    this.isExporting = false,
    this.lastResult,
    this.error,
    this.history = const [],
  });

  ExportState copyWith({
    bool? isExporting,
    ExportResult? lastResult,
    String? error,
    List<Map<String, dynamic>>? history,
    bool clearError = false,
  }) {
    return ExportState(
      isExporting: isExporting ?? this.isExporting,
      lastResult: lastResult ?? this.lastResult,
      error: clearError ? null : (error ?? this.error),
      history: history ?? this.history,
    );
  }
}

final exportProvider = StateNotifierProvider<ExportNotifier, ExportState>((ref) {
  return ExportNotifier(ref);
});

class ExportNotifier extends StateNotifier<ExportState> {
  final Ref _ref;

  ExportNotifier(this._ref) : super(const ExportState()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await DatabaseService.getExportHistory();
    state = state.copyWith(history: history);
  }

  Future<void> export({List<AttendanceRecord>? records, DateTime? month}) async {
    if (state.isExporting) return;

    state = state.copyWith(isExporting: true, clearError: true);
    final log = Logger();

    try {
      final deviceState = _ref.read(deviceProvider);
      final exportDir = await SettingsService.getExportDir();
      final data = records ?? deviceState.records;

      final result = await ExcelService.exportToExcel(
        records: data,
        exportDir: exportDir,
        now: month,
      );
      await DatabaseService.logExport(result);
      await _loadHistory();

      state = ExportState(
        isExporting: false,
        lastResult: result,
        history: state.history,
      );

      log.info('Exported: ${result.filePath} (${result.total} records)');
    } catch (e) {
      state = state.copyWith(isExporting: false, error: e.toString());
      log.error('Export failed: $e');
    }
  }
}
