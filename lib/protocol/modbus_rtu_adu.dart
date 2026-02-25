import 'dart:typed_data';

import 'modbus_crc16.dart';
import 'modbus_exception.dart';

/// Decoded RTU ADU frame containing the slave address and PDU.
class RtuAduFrame {
  final int slaveAddress;
  final Uint8List pdu;

  const RtuAduFrame({
    required this.slaveAddress,
    required this.pdu,
  });
}

/// Encodes and decodes Modbus RTU ADU frames (address + PDU + CRC16).
///
/// RTU frame format:
/// ```
/// | Slave Address (1B) | PDU... | CRC16 (2B, low byte first) |
/// ```
class ModbusRtuAdu {
  /// Minimum RTU frame size: 1 (address) + 1 (min PDU) + 2 (CRC) = 4 bytes.
  static const int minFrameSize = 4;

  /// Encode a PDU into an RTU frame with address and CRC16.
  static Uint8List encode({
    required int slaveAddress,
    required Uint8List pdu,
  }) {
    final data = Uint8List(1 + pdu.length);
    data[0] = slaveAddress;
    data.setAll(1, pdu);
    return ModbusCrc16.appendCrc(data);
  }

  /// Decode an RTU frame, validate CRC, extract address and PDU.
  ///
  /// Throws [ModbusException] if the frame is too short or CRC is invalid.
  static RtuAduFrame decode(Uint8List frame) {
    if (frame.length < minFrameSize) {
      throw ModbusException(
        exceptionCode: 0x04,
        message: 'RTU frame too short: ${frame.length} bytes '
            '(minimum $minFrameSize)',
      );
    }

    if (!ModbusCrc16.verify(frame)) {
      throw ModbusException(
        exceptionCode: 0x04,
        message: 'RTU frame CRC check failed',
      );
    }

    final slaveAddress = frame[0];
    final pdu = Uint8List.fromList(
        frame.sublist(1, frame.length - 2));

    return RtuAduFrame(
      slaveAddress: slaveAddress,
      pdu: pdu,
    );
  }
}
