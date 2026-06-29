import 'package:flutter/material.dart';
import '../core/logger.dart' show LogEntry, LogLevel;

class LogEntryWidget extends StatelessWidget {
  final LogEntry entry;

  const LogEntryWidget({super.key, required this.entry});

  Color _color(BuildContext context) {
    final theme = Theme.of(context);
    switch (entry.level) {
      case LogLevel.error:
        return theme.colorScheme.error;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.info:
        return theme.colorScheme.primary;
    }
  }

  String get _ts =>
      entry.timestamp.toIso8601String().replaceAll('T', ' ').substring(0, 19);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '[$_ts]',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: _color(context).withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              entry.level.name.toUpperCase(),
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _color(context),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              entry.message,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
