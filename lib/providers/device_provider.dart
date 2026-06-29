import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../models/attendance_record.dart';
import '../services/zkteco_service.dart';
import '../services/database_service.dart';
import '../services/excel_service.dart';
import '../services/settings_service.dart';
import '../services/scheduler_service.dart';
import '../core/logger.dart';
import '../core/exceptions.dart';
import 'settings_provider.dart';

class DeviceState {
  final bool isConnected;
  final bool isSyncing;
  final List<User> users;
  final List<AttendanceRecord> records;
  final String? error;
  final String? lastSyncTime;
  final int todayCount;

  const DeviceState({
    this.isConnected = false,
    this.isSyncing = false,
    this.users = const [],
    this.records = const [],
    this.error,
    this.lastSyncTime,
    this.todayCount = 0,
  });

  DeviceState copyWith({
    bool? isConnected,
    bool? isSyncing,
    List<User>? users,
    List<AttendanceRecord>? records,
    String? error,
    String? lastSyncTime,
    int? todayCount,
    bool clearError = false,
  }) {
    return DeviceState(
      isConnected: isConnected ?? this.isConnected,
      isSyncing: isSyncing ?? this.isSyncing,
      users: users ?? this.users,
      records: records ?? this.records,
      error: clearError ? null : (error ?? this.error),
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      todayCount: todayCount ?? this.todayCount,
    );
  }
}

final deviceProvider = StateNotifierProvider<DeviceNotifier, DeviceState>((ref) {
  return DeviceNotifier(ref);
});

class DeviceNotifier extends StateNotifier<DeviceState> {
  final Ref _ref;

  DeviceNotifier(this._ref) : super(const DeviceState()) {
    _loadCached();
  }

  Future<void> _loadCached() async {
    try {
      final users = await DatabaseService.getCachedUsers();
      final records = await DatabaseService.getCachedAttendance();
      final todayCount = await DatabaseService.getTodayCount();
      state = state.copyWith(
        users: users,
        records: records,
        todayCount: todayCount,
      );
    } catch (e) {
      Logger().error('Failed to load cached data: $e');
    }
  }

  Future<void> sync() async {
    if (state.isSyncing) return;

    state = state.copyWith(isSyncing: true, clearError: true);
    final log = Logger();

    try {
      final config = _ref.read(settingsProvider);
      log.info('=== Attendance sync started ===');

      final zk = ZkTecoService(
        ip: config.ip,
        port: config.port,
        timeout: config.timeout,
      );

      await zk.connect();
      state = state.copyWith(isConnected: true);

      final users = await zk.getUsers();
      log.info('Device returned ${users.length} user(s).');

      final records = await zk.getAttendances();
      log.info('Device returned ${records.length} raw attendance record(s).');

      final userMap = <String, User>{};
      for (final u in users) {
        userMap[u.userId] = u;
      }
      for (final r in records) {
        final user = userMap[r.deviceUserId];
        if (user != null) {
          r.name = user.name;
          r.cardNo = user.cardNo;
        }
      }

      await zk.disconnect();

      await DatabaseService.cacheUsers(users);
      await DatabaseService.cacheAttendance(records);

      final exportDir = await SettingsService.getExportDir();
      final result = await ExcelService.exportToExcel(
        records: records,
        exportDir: exportDir,
      );
      await DatabaseService.logExport(result);

      final todayCount = await DatabaseService.getTodayCount();
      final now = DateTime.now();
      final lastSync = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      state = DeviceState(
        isConnected: false,
        isSyncing: false,
        users: users,
        records: records,
        lastSyncTime: lastSync,
        todayCount: todayCount,
      );

      log.info('Sync complete. File: ${result.filePath} | total: ${result.total} | new: ${result.added}');
    } on ZKException catch (e) {
      state = state.copyWith(isSyncing: false, error: e.message);
      log.error('Sync failed: $e');
    } catch (e) {
      state = state.copyWith(isSyncing: false, error: 'Connection failed: $e');
      log.error('Sync failed: $e');
    }
  }
}
