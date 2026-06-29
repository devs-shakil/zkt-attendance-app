import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import '../core/constants.dart';

enum LogLevel { info, warning, error }

class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String? source;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.source,
  });
}

class Logger {
  static final Logger _instance = Logger._();
  factory Logger() => _instance;
  Logger._();

  final List<LogEntry> _entries = [];
  String? _logFilePath;
  bool _initialized = false;

  List<LogEntry> get entries => List.unmodifiable(_entries);

  Future<void> initialize() async {
    if (_initialized) return;
    if (!kIsWeb) {
      final appDir = await _getAppDir();
      _logFilePath = '${appDir}${Platform.pathSeparator}app.log';
      final dir = Directory(_logFilePath!).parent;
      if (!await dir.exists()) await dir.create(recursive: true);
    }
    _initialized = true;
  }

  Future<String> _getAppDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    return appDir.path;
  }

  void info(String message, {String? source}) => _log(LogLevel.info, message, source);
  void warn(String message, {String? source}) => _log(LogLevel.warning, message, source);
  void error(String message, {String? source}) => _log(LogLevel.error, message, source);

  void _log(LogLevel level, String message, String? source) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      source: source,
    );
    _entries.add(entry);

    if (_entries.length > AppConstants.maxLogEntries) {
      _entries.removeRange(0, _entries.length - AppConstants.maxLogEntries);
    }

    final ts = entry.timestamp.toIso8601String().replaceAll('T', ' ').substring(0, 19);
    final lvl = level.name.toUpperCase().padRight(7);
    final line = '[$ts] [$lvl] $message\n';

    if (_logFilePath != null) {
      if (!kIsWeb) {
        File(_logFilePath!).writeAsStringSync(line, mode: FileMode.append);
      }
    }
    // On web, print to console; on native, use stdout
    if (kIsWeb) {
      print(line.trimRight());
    } else {
      stdout.write(line);
    }
  }

  void clear() {
    _entries.clear();
  }
}
