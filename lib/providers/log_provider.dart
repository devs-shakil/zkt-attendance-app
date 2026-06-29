import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/logger.dart';
import '../core/logger.dart' show LogEntry;

final logProvider = NotifierProvider<LogNotifier, List<LogEntry>>(LogNotifier.new);

class LogNotifier extends Notifier<List<LogEntry>> {
  @override
  List<LogEntry> build() => [];

  void refresh() {
    state = List.from(Logger().entries);
  }

  void clear() {
    Logger().clear();
    state = [];
  }
}
