import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/settings_provider.dart';
import '../providers/device_provider.dart';
import '../services/settings_service.dart';
import '../services/scheduler_service.dart';
import '../services/database_service.dart';
import '../services/zkteco_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  final _timeoutController = TextEditingController();
  String _exportDir = '';
  int _scheduleHour = 23;
  int _scheduleMinute = 59;
  bool _scheduleEnabled = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final config = ref.read(settingsProvider);
    _ipController.text = config.ip;
    _portController.text = config.port.toString();
    _timeoutController.text = config.timeout.toString();
    _exportDir = await SettingsService.getExportDir();
    _scheduleHour = await SettingsService.getScheduleHour();
    _scheduleMinute = await SettingsService.getScheduleMinute();
    _scheduleEnabled = await SettingsService.isScheduleEnabled();
    setState(() {});
  }

  Future<void> _pickExportDir() async {
    final result = await FilePicker.platform.pickDirectory();
    if (result != null) {
      await SettingsService.setExportDir(result);
      setState(() => _exportDir = result);
    }
  }

  Future<void> _testConnection() async {
    final ip = _ipController.text.trim();
    final port = int.tryParse(_portController.text) ?? 4370;
    final timeout = int.tryParse(_timeoutController.text) ?? 10000;

    try {
      final zk = ZkTecoService(ip: ip, port: port, timeout: timeout);
      await zk.connect();
      await zk.disconnect();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Connection successful!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection failed: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _timeoutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader(theme, Icons.devices, 'Device Connection'),
          const SizedBox(height: 8),
          _buildTextField('IP Address', _ipController, Icons.router),
          const SizedBox(height: 12),
          _buildTextField('Port', _portController, Icons.settings_ethernet,
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _buildTextField('Timeout (ms)', _timeoutController, Icons.timer,
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _testConnection,
              icon: const Icon(Icons.wifi_find),
              label: const Text('Test Connection'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 24),

          _sectionHeader(theme, Icons.folder_open, 'Export'),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.folder),
            title: const Text('Export Directory'),
            subtitle: Text(_exportDir, style: theme.textTheme.bodySmall),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickExportDir,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          ),
          const SizedBox(height: 24),

          _sectionHeader(theme, Icons.schedule, 'Daily Schedule'),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: const Text('Enable daily sync'),
            subtitle: Text('Automatically sync at the scheduled time'),
            value: _scheduleEnabled,
            onChanged: (v) async {
              setState(() => _scheduleEnabled = v);
              await SettingsService.saveSchedule(_scheduleHour, _scheduleMinute, v);
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          if (_scheduleEnabled) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(width: 16),
                const Text('Time: '),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: DropdownButtonFormField<int>(
                    value: _scheduleHour,
                    items: List.generate(24, (i) => DropdownMenuItem(value: i, child: Text(i.toString().padLeft(2, '0')))),
                    onChanged: (v) async {
                      setState(() => _scheduleHour = v!);
                      await SettingsService.saveSchedule(_scheduleHour, _scheduleMinute, _scheduleEnabled);
                    },
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(':', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                SizedBox(
                  width: 80,
                  child: DropdownButtonFormField<int>(
                    value: _scheduleMinute,
                    items: List.generate(60, (i) => DropdownMenuItem(value: i, child: Text(i.toString().padLeft(2, '0')))),
                    onChanged: (v) async {
                      setState(() => _scheduleMinute = v!);
                      await SettingsService.saveSchedule(_scheduleHour, _scheduleMinute, _scheduleEnabled);
                    },
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),

          _sectionHeader(theme, Icons.storage, 'Data Management'),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.article_outlined),
            title: const Text('View Logs'),
            trailing: const Icon(Icons.chevron_right),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            onTap: () => Navigator.pushNamed(context, '/logs'),
          ),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.delete_sweep),
            title: const Text('Clear Cache'),
            subtitle: const Text('Remove cached users and attendance data'),
            trailing: const Icon(Icons.chevron_right),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear Cache?'),
                  content: const Text('This will remove all cached data. You can sync again later.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
                  ],
                ),
              );
              if (confirm == true) {
                await DatabaseService.clearCache();
                ref.read(deviceProvider.notifier).sync();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Cache cleared.'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 24),

          _sectionHeader(theme, Icons.info_outline, 'About'),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.info),
            title: const Text('Version'),
            subtitle: const Text('2.0.0'),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            tileColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(ThemeData theme, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon,
      {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
