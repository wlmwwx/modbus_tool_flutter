import 'dart:typed_data';

import 'modbus_exception.dart';

/// Decoded TCP ADU frame containing MBAP header fields and the PDU.
class TcpAduFrame {
  final int transactionId;
  final int unitId;
  final Uint8List pdu;

  const TcpAduFrame({
    required this.transactionId,
    required this.unitId,
    required this.pdu,
  });
}

/// Encodes and decodes Modbus TCP ADU frames (MBAP header + PDU).
///
/// MBAP header format (7 bytes):
/// ```
/// | Transaction ID (2B) | Protocol ID (2B, 0x0000) | Length (2B) | Unit ID (1B) |
/// ```
/// Length = 1 (unit ID) + PDU length.
/// All multi-byte fields are big-endian.
class ModbusTcpAdu {
  /// Minimum MBAP header size in bytes.
  static const int mbapHeaderSize = 7;

  /// Encode a PDU into a TCP ADU frame with MBAP header.
  static Uint8List encode({
    required int transactionId,
    required int unitId,
    required Uint8List pdu,
  }) {
    final length = 1 + pdu.length; // unit ID + PDU
    final frame = Uint8List(mbapHeaderSize + pdu.length);
    final byteData = ByteData.sublistView(frame);

    byteData.setUint16(0, transactionId, Endian.big); // Transaction ID
    byteData.setUint16(2, 0x0000, Endian.big); // Protocol ID
    byteData.setUint16(4, length, Endian.big); // Length
    frame[6] = unitId; // Unit ID
    frame.setAll(7, pdu); // PDU

    return frame;
  }

  /// Decode a TCP ADU frame, extract transaction ID, unit ID, and PDU.
  ///
  /// Throws [ModbusException] if the frame is too short or malformed.
  static TcpAduFrame decode(Uint8List frame) {
    if (frame.length < mbapHeaderSize) {
      throw ModbusException(
        exceptionCode: 0x04,
        message: 'TCP ADU frame too short: ${frame.length} bytes '
            '(minimum $mbapHeaderSize)',
      );
    }

    final byteData = ByteData.sublistView(frame);
    final transactionId = byteData.getUint16(0, Endian.big);
    final length = byteData.getUint16(4, Endian.big);
    final unitId = frame[6];

    final pduLength = length - 1;
    if (frame.length < mbapHeaderSize + pduLength) {
      throw ModbusException(
        exceptionCode: 0x04,
        message: 'TCP ADU frame incomplete: expected '
            '${mbapHeaderSize + pduLength} bytes, got ${frame.length}',
      );
    }

    final pdu = Uint8List.sublistView(frame, mbapHeaderSize,
        mbapHeaderSize + pduLength);

    return TcpAduFrame(
      transactionId: transactionId,
      unitId: unitId,
      pdu: Uint8List.fromList(pdu),
    );
  }

  /// Extract a complete frame from a TCP stream buffer.
  ///
  /// Returns the frame if complete, `null` if more data is needed.
  /// This handles TCP stream fragmentation by checking the MBAP length field.
  static TcpAduFrame? extractFrame(Uint8List buffer) {
    if (buffer.length < mbapHeaderSize) {
      return null;
    }

    final byteData = ByteData.sublistView(buffer);
    final length = byteData.getUint16(4, Endian.big);
    final totalFrameSize = 6 + length; // 6 bytes header (excl. unit ID) + length

    if (buffer.length < totalFrameSize) {
      return null;
    }

    final frameBytes = Uint8List.sublistView(buffer, 0, totalFrameSize);
    return decode(Uint8List.fromList(frameBytes));
  }
}
