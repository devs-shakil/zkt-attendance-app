import 'dart:async';
import 'package:flutter/foundation.dart' show TargetPlatform, kIsWeb, defaultTargetPlatform;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_config.dart';

class SettingsService {
  static const _keyIp = 'device_ip';
  static const _keyPort = 'device_port';
  static const _keySerialNumber = 'device_serial';
  static const _keyTimeout = 'device_timeout';
  static const _keyExportDir = 'export_dir';
  static const _keyScheduleHour = 'schedule_hour';
  static const _keyScheduleMinute = 'schedule_minute';
  static const _keyScheduleEnabled = 'schedule_enabled';

  static Future<DeviceConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return DeviceConfig(
      ip: prefs.getString(_keyIp) ?? '192.168.68.201',
      port: prefs.getInt(_keyPort) ?? 4370,
      serialNumber: prefs.getString(_keySerialNumber) ?? '',
      timeout: prefs.getInt(_keyTimeout) ?? 10000,
    );
  }

  static Future<void> saveConfig(DeviceConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyIp, config.ip);
    await prefs.setInt(_keyPort, config.port);
    await prefs.setString(_keySerialNumber, config.serialNumber);
    await prefs.setInt(_keyTimeout, config.timeout);
  }

  static Future<String> getExportDir() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyExportDir) ?? _defaultExportDir();
  }

  static Future<void> setExportDir(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyExportDir, path);
  }

  static Future<int> getScheduleHour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyScheduleHour) ?? 23;
  }

  static Future<int> getScheduleMinute() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyScheduleMinute) ?? 59;
  }

  static Future<bool> isScheduleEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyScheduleEnabled) ?? false;
  }

  static Future<void> saveSchedule(int hour, int minute, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyScheduleHour, hour);
    await prefs.setInt(_keyScheduleMinute, minute);
    await prefs.setBool(_keyScheduleEnabled, enabled);
  }

  static String _defaultExportDir() {
    if (kIsWeb) return './Attendance/Exports';
    if (defaultTargetPlatform == TargetPlatform.windows) return r'D:\Attendance\Exports';
    if (defaultTargetPlatform == TargetPlatform.android) return '/storage/emulated/0/Download/Attendance';
    return './Attendance/Exports';
  }
}
