import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/export_provider.dart';
import '../services/database_service.dart';
import 'package:intl/intl.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final exportState = ref.watch(exportProvider);
    final theme = Theme.of(context);

    final monthLabel = DateFormat('MMMM yyyy').format(_selectedMonth);
    final history = exportState.history;

    return Scaffold(
      appBar: AppBar(title: const Text('Export to Excel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setState(() {
                          _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                        }),
                      ),
                      Text(
                        monthLabel,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => setState(() {
                          _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (exportState.lastResult != null && exportState.lastResult!.total > 0) ...[
                    _infoRow(theme, 'Records this month', exportState.lastResult!.total.toString()),
                    const SizedBox(height: 4),
                    _infoRow(theme, 'New in this export', exportState.lastResult!.added.toString()),
                    const SizedBox(height: 4),
                    _infoRow(theme, 'File', 'Attendance-${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}.xlsx'),
                  ],

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: exportState.isExporting
                          ? null
                          : () => ref.read(exportProvider.notifier).export(month: _selectedMonth),
                      icon: exportState.isExporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.table_chart),
                      label: Text(exportState.isExporting ? 'Exporting...' : 'Export to Excel'),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (history.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Export History',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...history.take(10).map((h) {
              final month = h['month'] as String? ?? '';
              final total = h['total'] as int? ?? 0;
              final filePath = h['file_path'] as String? ?? '';
              final exportedAt = h['exported_at'] as int? ?? 0;
              final dateStr = exportedAt > 0
                  ? DateTime.fromMillisecondsSinceEpoch(exportedAt)
                      .toIso8601String()
                      .replaceAll('T', ' ')
                      .substring(0, 10)
                  : '';

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.2)),
                ),
                child: ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('$month ($total records)'),
                  subtitle: Text(dateStr, style: theme.textTheme.bodySmall),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(ThemeData theme, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
