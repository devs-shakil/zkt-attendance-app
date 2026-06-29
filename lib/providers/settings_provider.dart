import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/device_config.dart';
import '../services/settings_service.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, DeviceConfig>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<DeviceConfig> {
  SettingsNotifier() : super(const DeviceConfig()) {
    _load();
  }

  Future<void> _load() async {
    state = await SettingsService.loadConfig();
  }

  Future<void> save(DeviceConfig config) async {
    await SettingsService.saveConfig(config);
    state = config;
  }

  Future<void> updateIp(String ip) async {
    final newConfig = state.copyWith(ip: ip);
    await save(newConfig);
  }

  Future<void> updatePort(int port) async {
    final newConfig = state.copyWith(port: port);
    await save(newConfig);
  }
}
