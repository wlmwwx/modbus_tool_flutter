import 'dart:typed_data';

import '../models/register_data.dart';

class ValueFormatter {
  /// Format a register value according to the specified format.
  /// For 32-bit formats, [nextRegisterValue] is the next register
  /// (needed for combining two 16-bit registers).
  static String format(
    int rawValue,
    DataFormat format, {
    int? nextRegisterValue,
  }) {
    switch (format) {
      case DataFormat.signed16:
        final v = rawValue > 32767 ? rawValue - 65536 : rawValue;
        return v.toString();
      case DataFormat.unsigned16:
        return rawValue.toString();
      case DataFormat.signed32be:
        return _toSigned32((rawValue << 16) | (nextRegisterValue ?? 0))
            .toString();
      case DataFormat.signed32le:
        return _toSigned32(((nextRegisterValue ?? 0) << 16) | rawValue)
            .toString();
      case DataFormat.unsigned32be:
        return ((rawValue << 16) | (nextRegisterValue ?? 0)).toString();
      case DataFormat.unsigned32le:
        return (((nextRegisterValue ?? 0) << 16) | rawValue).toString();
      case DataFormat.float32be:
        return _toFloat32((rawValue << 16) | (nextRegisterValue ?? 0))
            .toStringAsFixed(4);
      case DataFormat.float32le:
        return _toFloat32(((nextRegisterValue ?? 0) << 16) | rawValue)
            .toStringAsFixed(4);
      case DataFormat.hex:
        return rawValue.toRadixString(16).toUpperCase().padLeft(4, '0');
      case DataFormat.binary:
        return rawValue.toRadixString(2).padLeft(16, '0');
      case DataFormat.ascii:
        final high = (rawValue >> 8) & 0xFF;
        final low = rawValue & 0xFF;
        return String.fromCharCodes([
          if (high >= 32 && high <= 126) high else 46,
          if (low >= 32 && low <= 126) low else 46,
        ]);
    }
  }

  static int _toSigned32(int value) {
    if (value >= 0x80000000) return value - 0x100000000;
    return value;
  }

  static double _toFloat32(int intBits) {
    final bytes = ByteData(4);
    bytes.setUint32(0, intBits);
    return bytes.getFloat32(0);
  }

  /// Format a hex string for the raw 16-bit value (always shown).
  static String formatHex(int rawValue) {
    return rawValue.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
