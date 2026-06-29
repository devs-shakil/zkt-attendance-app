import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/device_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/connection_indicator.dart';
import '../widgets/sync_button.dart';
import '../widgets/record_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceState = ref.watch(deviceProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance System'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(deviceProvider.notifier).sync(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ConnectionIndicator(
              isConnected: deviceState.isConnected || deviceState.isSyncing,
              ip: deviceState.isConnected ? '192.168.68.201' : null,
              lastSync: deviceState.lastSyncTime,
            ),
            const SizedBox(height: 16),

            if (deviceState.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        deviceState.error!,
                        style: TextStyle(color: theme.colorScheme.onErrorContainer),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {},
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ],
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.people,
                    label: 'Users',
                    value: deviceState.users.length.toString(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.fingerprint,
                    label: 'Punches Today',
                    value: deviceState.todayCount.toString(),
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.check_circle,
                    label: 'Total Records',
                    value: deviceState.records.length.toString(),
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            SyncButton(
              isSyncing: deviceState.isSyncing,
              onPressed: () => ref.read(deviceProvider.notifier).sync(),
            ),
            const SizedBox(height: 20),

            if (deviceState.records.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activity',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...deviceState.records.take(5).map(
                    (r) => RecordTile(record: r),
                  ),
            ] else
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.sync_disabled,
                          size: 64, color: theme.colorScheme.outline),
                      const SizedBox(height: 16),
                      Text(
                        'No data yet.\nTap "Sync Now" to fetch attendance.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
