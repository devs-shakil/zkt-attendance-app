import 'package:flutter/material.dart';
import '../models/attendance_record.dart';

class RecordTile extends StatelessWidget {
  final AttendanceRecord record;

  const RecordTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    String dateStr = record.timestamp.toIso8601String().replaceAll('T', ' ').substring(0, 19);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            (record.name ?? '?').isNotEmpty
                ? record.name![0].toUpperCase()
                : '?',
            style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
          ),
        ),
        title: Text(
          record.name ?? 'Unknown',
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          record.cardNo ?? 'No Card',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Text(
          dateStr,
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
