import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/log_provider.dart';
import '../widgets/log_entry_widget.dart';
import '../core/logger.dart' show LogLevel, LogEntry;
import '../core/logger.dart';

class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  LogLevel? _filterLevel;

  @override
  void initState() {
    super.initState();
    ref.read(logProvider.notifier).refresh();
  }

  List<LogEntry> get _filtered {
    final entries = ref.read(logProvider);
    if (_filterLevel == null) return entries;
    return entries.where((e) => e.level == _filterLevel).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear',
            onPressed: () {
              ref.read(logProvider.notifier).clear();
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _filterChip(theme, 'All', null),
                const SizedBox(width: 8),
                _filterChip(theme, 'Info', LogLevel.info, Colors.green),
                const SizedBox(width: 8),
                _filterChip(theme, 'Warning', LogLevel.warning, Colors.orange),
                const SizedBox(width: 8),
                _filterChip(theme, 'Error', LogLevel.error, Colors.red),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Text(
                      'No log entries.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => LogEntryWidget(entry: _filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(ThemeData theme, String label, LogLevel? level, [Color? color]) {
    final selected = _filterLevel == level;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filterLevel = level),
      selectedColor: color?.withOpacity(0.2),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: selected ? color : null,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
