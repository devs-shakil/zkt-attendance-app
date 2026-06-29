import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/logger.dart';
import '../core/logger.dart' show LogEntry;

final logProvider = StateNotifierProvider<LogNotifier, List<LogEntry>>((ref) {
  return LogNotifier();
});

class LogNotifier extends StateNotifier<List<LogEntry>> {
  LogNotifier() : super([]);

  void refresh() {
    state = List.from(Logger().entries);
  }

  void clear() {
    Logger().clear();
    state = [];
  }
}
