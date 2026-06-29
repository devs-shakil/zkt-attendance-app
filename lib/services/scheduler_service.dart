import 'dart:async';
import 'package:flutter/foundation.dart' show TargetPlatform, kIsWeb, defaultTargetPlatform;
import '../core/logger.dart';

class SchedulerService {
  static bool _initialized = false;
  static Timer? _checkTimer;

  /// Start scheduling based on platform.
  /// On Android: WorkManager is configured in main.dart.
  /// On Windows: a periodic Timer checks every minute if it's time to sync.
  static Future<void> initialize({
    required Future<void> Function() onSync,
    required int hour,
    required int minute,
    required bool enabled,
  }) async {
    if (_initialized) {
      await cancel();
    }

    if (!enabled) return;

    if (kIsWeb) {
      _checkTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        final now = DateTime.now();
        if (now.hour == hour && now.minute == minute) {
          Logger().info('Scheduled sync triggered at ${now.hour}:${now.minute.toString().padLeft(2, '0')}.');
          onSync();
        }
      });
    } else if (defaultTargetPlatform == TargetPlatform.windows) {
      _checkTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        final now = DateTime.now();
        if (now.hour == hour && now.minute == minute) {
          Logger().info('Scheduled sync triggered at ${now.hour}:${now.minute.toString().padLeft(2, '0')}.');
          onSync();
        }
      });
    }

    _initialized = true;
    Logger().info('Scheduler initialized. Daily sync at $hour:${minute.toString().padLeft(2, '0')}.');
  }

  static Future<void> cancel() async {
    _checkTimer?.cancel();
    _checkTimer = null;
    _initialized = false;
    Logger().info('Scheduler cancelled.');
  }

  static bool get isRunning => _initialized;
}
