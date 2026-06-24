/// Represents a Modbus protocol exception returned by a slave device.
class ModbusException implements Exception {
  final int functionCode;
  final int exceptionCode;
  final String message;

  ModbusException({
    this.functionCode = 0,
    required this.exceptionCode,
    String? message,
  }) : message = message ?? _defaultMessage(exceptionCode);

  static String _defaultMessage(int code) {
    switch (code) {
      case 0x01:
        return 'Illegal Function';
      case 0x02:
        return 'Illegal Data Address';
      case 0x03:
        return 'Illegal Data Value';
      case 0x04:
        return 'Slave Device Failure';
      case 0x05:
        return 'Acknowledge';
      case 0x06:
        return 'Slave Device Busy';
      default:
        return 'Unknown exception code: $code';
    }
  }

  @override
  String toString() =>
      'ModbusException(FC:0x${functionCode.toRadixString(16)}, '
      'code:0x${exceptionCode.toRadixString(16)}, $message)';
}
