import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' show join;
import '../models/user.dart';
import '../models/attendance_record.dart';
import '../models/export_result.dart';
import '../core/logger.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'attendance.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            uid INTEGER PRIMARY KEY,
            name TEXT,
            cardNo TEXT,
            userId TEXT,
            role INTEGER,
            last_synced INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE attendance (
            uniqueKey TEXT PRIMARY KEY,
            deviceUserId TEXT,
            name TEXT,
            cardNo TEXT,
            timestamp INTEGER,
            synced_at INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE export_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            file_path TEXT,
            total INTEGER,
            added INTEGER,
            month TEXT,
            exported_at INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
      },
    );
  }

  static Future<void> cacheUsers(List<User> users) async {
    final db = await database;
    final batch = db.batch();
    for (final u in users) {
      batch.insert('users', u.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  static Future<List<User>> getCachedUsers() async {
    final db = await database;
    final maps = await db.query('users');
    return maps.map(User.fromMap).toList();
  }

  static Future<void> cacheAttendance(List<AttendanceRecord> records) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final r in records) {
      batch.insert('attendance', {
        ...r.toMap(),
        'synced_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  static Future<List<AttendanceRecord>> getCachedAttendance({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;

    if (startDate != null && endDate != null) {
      where = 'timestamp >= ? AND timestamp <= ?';
      whereArgs = [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch];
    }

    final maps = await db.query(
      'attendance',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'timestamp DESC',
      limit: 5000,
    );
    return maps.map(AttendanceRecord.fromMap).toList();
  }

  static Future<int> getTodayCount() async {
    final db = await database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM attendance WHERE timestamp >= ? AND timestamp <= ?',
      [start, end],
    );
    return (result.first['cnt'] as int?) ?? 0;
  }

  static Future<List<AttendanceRecord>> getRecentAttendance({int limit = 10}) async {
    final db = await database;
    final maps = await db.query(
      'attendance',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map(AttendanceRecord.fromMap).toList();
  }

  static Future<void> logExport(ExportResult result) async {
    final db = await database;
    await db.insert('export_log', {
      'file_path': result.filePath,
      'total': result.total,
      'added': result.added,
      'month': '${result.month.year}-${result.month.month.toString().padLeft(2, '0')}',
      'exported_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  static Future<List<Map<String, dynamic>>> getExportHistory() async {
    final db = await database;
    return db.query('export_log', orderBy: 'exported_at DESC');
  }

  static Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<String?> getSetting(String key) async {
    final db = await database;
    final maps = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return maps.isEmpty ? null : maps.first['value'] as String?;
  }

  static Future<void> clearCache() async {
    final db = await database;
    await db.delete('users');
    await db.delete('attendance');
    Logger().info('Cache cleared.');
  }

  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
