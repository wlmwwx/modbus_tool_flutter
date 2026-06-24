import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/register_data.dart';
import '../models/log_entry.dart';
import '../utils/value_formatter.dart';

class DataExport {
  /// Export register snapshot to CSV.
  static Future<void> exportSnapshot({
    required List<RegisterValue> registers,
    required String title,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln('Address,Value (Dec),Value (Hex),Alias');
    for (final reg in registers) {
      final formatted = ValueFormatter.format(reg.rawValue, reg.format);
      final hex = ValueFormatter.formatHex(reg.rawValue);
      final safeAlias = reg.alias.replaceAll('"', '""');
      buffer.writeln('${reg.address},$formatted,$hex,"$safeAlias"');
    }
    await _shareFile(buffer.toString(), '${title}_snapshot.csv');
  }

  /// Export log history to CSV.
  static Future<void> exportLog(List<LogEntry> entries) async {
    final buffer = StringBuffer();
    buffer.writeln('Timestamp,Direction,Data,Error');
    for (final entry in entries) {
      final time = entry.timestamp.toIso8601String();
      final dir = entry.direction.name;
      final hex = entry.data
          .map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0'))
          .join(' ');
      final error = (entry.errorMessage ?? '').replaceAll('"', '""');
      buffer.writeln('$time,$dir,"$hex","$error"');
    }
    await _shareFile(buffer.toString(), 'modbus_log.csv');
  }

  static Future<void> _shareFile(String content, String filename) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(content);
    await Share.shareXFiles([XFile(file.path)], subject: filename);
  }
}
