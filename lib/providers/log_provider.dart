import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/log_entry.dart';

class LogNotifier extends StateNotifier<List<LogEntry>> {
  static const maxEntries = 10000;
  bool _paused = false;
  final List<LogEntry> _entries = [];
  Timer? _flushTimer;

  LogNotifier() : super([]);

  bool get isPaused => _paused;

  void addEntry(LogEntry entry) {
    if (_paused) return;
    _entries.add(entry);
    if (_entries.length > maxEntries) {
      _entries.removeRange(0, _entries.length - maxEntries);
    }
    // Debounce state updates to batch multiple entries per event loop tick.
    _flushTimer ??= Timer(Duration.zero, _flush);
  }

  void _flush() {
    _flushTimer = null;
    if (mounted) {
      state = List.of(_entries);
    }
  }

  void clear() {
    _entries.clear();
    _flushTimer?.cancel();
    _flushTimer = null;
    state = [];
  }

  void pause() => _paused = true;
  void resume() => _paused = false;

  @override
  void dispose() {
    _flushTimer?.cancel();
    super.dispose();
  }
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
