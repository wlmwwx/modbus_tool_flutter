import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/log_entry.dart';

class LogNotifier extends StateNotifier<List<LogEntry>> {
  static const maxEntries = 10000;
  bool _paused = false;

  LogNotifier() : super([]);

  bool get isPaused => _paused;

  void addEntry(LogEntry entry) {
    if (_paused) return;
    if (state.length >= maxEntries) {
      state = [...state.sublist(state.length - maxEntries + 1), entry];
    } else {
      state = [...state, entry];
    }
  }

  void clear() => state = [];

  void pause() => _paused = true;
  void resume() => _paused = false;
}

final logProvider =
    StateNotifierProvider<LogNotifier, List<LogEntry>>((ref) {
  return LogNotifier();
});

// Filter state
final logFilterProvider = StateProvider<LogDirection?>((ref) => null);

// Filtered log entries
final filteredLogProvider = Provider<List<LogEntry>>((ref) {
  final entries = ref.watch(logProvider);
  final filter = ref.watch(logFilterProvider);
  if (filter == null) return entries;
  return entries.where((e) => e.direction == filter).toList();
});
