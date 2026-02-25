import 'package:freezed_annotation/freezed_annotation.dart';

part 'log_entry.freezed.dart';

enum LogDirection { tx, rx, error }

@freezed
class LogEntry with _$LogEntry {
  const factory LogEntry({
    required DateTime timestamp,
    required LogDirection direction,
    required List<int> data,
    String? errorMessage,
  }) = _LogEntry;
}
