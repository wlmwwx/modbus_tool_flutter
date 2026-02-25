import 'dart:typed_data';

import 'modbus_exception.dart';

// ---------------------------------------------------------------------------
// Modbus function codes
// ---------------------------------------------------------------------------

/// Standard Modbus function codes.
class ModbusFunctionCode {
  static const int readCoils = 0x01;
  static const int readDiscreteInputs = 0x02;
  static const int readHoldingRegisters = 0x03;
  static const int readInputRegisters = 0x04;
  static const int writeSingleCoil = 0x05;
  static const int writeSingleRegister = 0x06;
  static const int writeMultipleCoils = 0x0F;
  static const int writeMultipleRegisters = 0x10;
}

// ---------------------------------------------------------------------------
// Response data class
// ---------------------------------------------------------------------------

/// Result of decoding a Modbus response PDU.
class ModbusPduResponse {
  final int functionCode;
  final bool isException;
  final int? exceptionCode;

  /// Register values for FC03/04 responses.
  final List<int>? values;

  /// Coil/discrete-input values for FC01/02 responses.
  final List<bool>? coils;

  /// Start address echoed back in write responses (FC05/06/15/16).
  final int? address;

  /// Quantity echoed back in FC15/16 responses, or value in FC05/06.
  final int? quantity;

  const ModbusPduResponse({
    required this.functionCode,
    this.isException = false,
    this.exceptionCode,
    this.values,
    this.coils,
    this.address,
    this.quantity,
  });
}

// ---------------------------------------------------------------------------
// Decoded request data classes (for Slave side)
// ---------------------------------------------------------------------------

/// Decoded read request (FC01-04).
class ModbusReadRequest {
  final int functionCode;
  final int startAddress;
  final int quantity;

  const ModbusReadRequest({
    required this.functionCode,
    required this.startAddress,
    required this.quantity,
  });
}

/// Decoded write-single-coil request (FC05).
class ModbusWriteSingleCoilRequest {
  final int address;
  final bool value;

  const ModbusWriteSingleCoilRequest({
    required this.address,
    required this.value,
  });
}

/// Decoded write-single-register request (FC06).
class ModbusWriteSingleRegisterRequest {
  final int address;
  final int value;

  const ModbusWriteSingleRegisterRequest({
    required this.address,
    required this.value,
  });
}

/// Decoded write-multiple-coils request (FC15/0x0F).
class ModbusWriteMultipleCoilsRequest {
  final int startAddress;
  final List<bool> values;

  const ModbusWriteMultipleCoilsRequest({
    required this.startAddress,
    required this.values,
  });
}

/// Decoded write-multiple-registers request (FC16/0x10).
class ModbusWriteMultipleRegistersRequest {
  final int startAddress;
  final List<int> values;

  const ModbusWriteMultipleRegistersRequest({
    required this.startAddress,
    required this.values,
  });
}

// ---------------------------------------------------------------------------
// PDU Codec
// ---------------------------------------------------------------------------

/// Encodes and decodes Modbus PDUs (function code + data, no slave address or CRC).
///
/// All multi-byte values are big-endian (network byte order) per the Modbus spec.
class ModbusPdu {
  // =========================================================================
  // Request encoding (Master sends)
  // =========================================================================

  /// FC01 – Read Coils request.
  static Uint8List readCoilsRequest(int startAddress, int quantity) {
    return _readRequest(ModbusFunctionCode.readCoils, startAddress, quantity);
  }

  /// FC02 – Read Discrete Inputs request.
  static Uint8List readDiscreteInputsRequest(int startAddress, int quantity) {
    return _readRequest(
        ModbusFunctionCode.readDiscreteInputs, startAddress, quantity);
  }

  /// FC03 – Read Holding Registers request.
  static Uint8List readHoldingRegistersRequest(int startAddress, int quantity) {
    return _readRequest(
        ModbusFunctionCode.readHoldingRegisters, startAddress, quantity);
  }

  /// FC04 – Read Input Registers request.
  static Uint8List readInputRegistersRequest(int startAddress, int quantity) {
    return _readRequest(
        ModbusFunctionCode.readInputRegisters, startAddress, quantity);
  }

  /// FC05 – Write Single Coil request.
  static Uint8List writeSingleCoilRequest(int address, bool value) {
    final pdu = Uint8List(5);
    pdu[0] = ModbusFunctionCode.writeSingleCoil;
    _writeUint16(pdu, 1, address);
    _writeUint16(pdu, 3, value ? 0xFF00 : 0x0000);
    return pdu;
  }

  /// FC06 – Write Single Register request.
  static Uint8List writeSingleRegisterRequest(int address, int value) {
    final pdu = Uint8List(5);
    pdu[0] = ModbusFunctionCode.writeSingleRegister;
    _writeUint16(pdu, 1, address);
    _writeUint16(pdu, 3, value);
    return pdu;
  }

  /// FC15 (0x0F) – Write Multiple Coils request.
  static Uint8List writeMultipleCoilsRequest(
      int startAddress, List<bool> values) {
    final quantity = values.length;
    final byteCount = (quantity + 7) ~/ 8;
    final pdu = Uint8List(6 + byteCount);
    pdu[0] = ModbusFunctionCode.writeMultipleCoils;
    _writeUint16(pdu, 1, startAddress);
    _writeUint16(pdu, 3, quantity);
    pdu[5] = byteCount;
    _packBools(pdu, 6, values);
    return pdu;
  }

  /// FC16 (0x10) – Write Multiple Registers request.
  static Uint8List writeMultipleRegistersRequest(
      int startAddress, List<int> values) {
    final quantity = values.length;
    final byteCount = quantity * 2;
    final pdu = Uint8List(6 + byteCount);
    pdu[0] = ModbusFunctionCode.writeMultipleRegisters;
    _writeUint16(pdu, 1, startAddress);
    _writeUint16(pdu, 3, quantity);
    pdu[5] = byteCount;
    for (var i = 0; i < quantity; i++) {
      _writeUint16(pdu, 6 + i * 2, values[i]);
    }
    return pdu;
  }

  // =========================================================================
  // Response encoding (Slave sends)
  // =========================================================================

  /// FC01 – Read Coils response.
  static Uint8List readCoilsResponse(List<bool> coils) {
    return _readBitsResponse(ModbusFunctionCode.readCoils, coils);
  }

  /// FC02 – Read Discrete Inputs response.
  static Uint8List readDiscreteInputsResponse(List<bool> coils) {
    return _readBitsResponse(ModbusFunctionCode.readDiscreteInputs, coils);
  }

  /// FC03 – Read Holding Registers response.
  static Uint8List readHoldingRegistersResponse(List<int> values) {
    return _readRegistersResponse(
        ModbusFunctionCode.readHoldingRegisters, values);
  }

  /// FC04 – Read Input Registers response.
  static Uint8List readInputRegistersResponse(List<int> values) {
    return _readRegistersResponse(
        ModbusFunctionCode.readInputRegisters, values);
  }

  /// FC05 – Write Single Coil response (echo of request).
  static Uint8List writeSingleCoilResponse(int address, bool value) {
    return writeSingleCoilRequest(address, value);
  }

  /// FC06 – Write Single Register response (echo of request).
  static Uint8List writeSingleRegisterResponse(int address, int value) {
    return writeSingleRegisterRequest(address, value);
  }

  /// FC15 – Write Multiple Coils response.
  static Uint8List writeMultipleCoilsResponse(
      int startAddress, int quantity) {
    final pdu = Uint8List(5);
    pdu[0] = ModbusFunctionCode.writeMultipleCoils;
    _writeUint16(pdu, 1, startAddress);
    _writeUint16(pdu, 3, quantity);
    return pdu;
  }

  /// FC16 – Write Multiple Registers response.
  static Uint8List writeMultipleRegistersResponse(
      int startAddress, int quantity) {
    final pdu = Uint8List(5);
    pdu[0] = ModbusFunctionCode.writeMultipleRegisters;
    _writeUint16(pdu, 1, startAddress);
    _writeUint16(pdu, 3, quantity);
    return pdu;
  }

  /// Exception response: (FC | 0x80) + exceptionCode.
  static Uint8List exceptionResponse(int functionCode, int exceptionCode) {
    final pdu = Uint8List(2);
    pdu[0] = functionCode | 0x80;
    pdu[1] = exceptionCode;
    return pdu;
  }

  // =========================================================================
  // Response decoding (Master receives)
  // =========================================================================

  /// Generic response decoder. Detects exceptions and dispatches.
  static ModbusPduResponse decodeResponse(Uint8List pdu) {
    if (pdu.isEmpty) {
      throw ArgumentError('PDU is empty');
    }

    final fc = pdu[0];

    // Exception response
    if (fc & 0x80 != 0) {
      final originalFc = fc & 0x7F;
      final exCode = pdu.length > 1 ? pdu[1] : 0;
      return ModbusPduResponse(
        functionCode: originalFc,
        isException: true,
        exceptionCode: exCode,
      );
    }

    switch (fc) {
      case ModbusFunctionCode.readCoils:
      case ModbusFunctionCode.readDiscreteInputs:
        // Cannot determine quantity from PDU alone; caller should use
        // decodeReadCoilsResponse with explicit quantity.
        final byteCount = pdu[1];
        final coils = _unpackBools(pdu, 2, byteCount * 8);
        return ModbusPduResponse(
          functionCode: fc,
          coils: coils,
        );

      case ModbusFunctionCode.readHoldingRegisters:
      case ModbusFunctionCode.readInputRegisters:
        return _decodeReadRegistersResponseImpl(pdu);

      case ModbusFunctionCode.writeSingleCoil:
      case ModbusFunctionCode.writeSingleRegister:
      case ModbusFunctionCode.writeMultipleCoils:
      case ModbusFunctionCode.writeMultipleRegisters:
        return _decodeWriteResponseImpl(pdu);

      default:
        throw ModbusException(
          functionCode: fc,
          exceptionCode: 0x01,
          message: 'Unsupported function code: 0x${fc.toRadixString(16)}',
        );
    }
  }

  /// Decode FC03/04 register-read response.
  static ModbusPduResponse decodeReadRegistersResponse(Uint8List pdu) {
    return _decodeReadRegistersResponseImpl(pdu);
  }

  /// Decode FC01/02 coil/discrete-input response with known [quantity].
  static ModbusPduResponse decodeReadCoilsResponse(
      Uint8List pdu, int quantity) {
    final fc = pdu[0];
    // pdu[1] = byte count
    final coils = _unpackBools(pdu, 2, quantity);
    return ModbusPduResponse(
      functionCode: fc,
      coils: coils,
    );
  }

  /// Decode FC05/06/15/16 write echo response.
  static ModbusPduResponse decodeWriteResponse(Uint8List pdu) {
    return _decodeWriteResponseImpl(pdu);
  }

  // =========================================================================
  // Request decoding (Slave receives)
  // =========================================================================

  /// Decode FC01-04 read request.
  static ModbusReadRequest decodeReadRequest(Uint8List pdu) {
    if (pdu.length < 5) {
      throw ArgumentError('Read request PDU too short: ${pdu.length}');
    }
    return ModbusReadRequest(
      functionCode: pdu[0],
      startAddress: _readUint16(pdu, 1),
      quantity: _readUint16(pdu, 3),
    );
  }

  /// Decode FC05 write single coil request.
  static ModbusWriteSingleCoilRequest decodeWriteSingleCoilRequest(
      Uint8List pdu) {
    if (pdu.length < 5) {
      throw ArgumentError(
          'Write single coil request PDU too short: ${pdu.length}');
    }
    final address = _readUint16(pdu, 1);
    final rawValue = _readUint16(pdu, 3);
    return ModbusWriteSingleCoilRequest(
      address: address,
      value: rawValue == 0xFF00,
    );
  }

  /// Decode FC06 write single register request.
  static ModbusWriteSingleRegisterRequest decodeWriteSingleRegisterRequest(
      Uint8List pdu) {
    if (pdu.length < 5) {
      throw ArgumentError(
          'Write single register request PDU too short: ${pdu.length}');
    }
    return ModbusWriteSingleRegisterRequest(
      address: _readUint16(pdu, 1),
      value: _readUint16(pdu, 3),
    );
  }

  /// Decode FC15 (0x0F) write multiple coils request.
  static ModbusWriteMultipleCoilsRequest decodeWriteMultipleCoilsRequest(
      Uint8List pdu) {
    if (pdu.length < 6) {
      throw ArgumentError(
          'Write multiple coils request PDU too short: ${pdu.length}');
    }
    final startAddress = _readUint16(pdu, 1);
    final quantity = _readUint16(pdu, 3);
    // pdu[5] = byte count
    final values = _unpackBools(pdu, 6, quantity);
    return ModbusWriteMultipleCoilsRequest(
      startAddress: startAddress,
      values: values,
    );
  }

  /// Decode FC16 (0x10) write multiple registers request.
  static ModbusWriteMultipleRegistersRequest
      decodeWriteMultipleRegistersRequest(Uint8List pdu) {
    if (pdu.length < 6) {
      throw ArgumentError(
          'Write multiple registers request PDU too short: ${pdu.length}');
    }
    final startAddress = _readUint16(pdu, 1);
    final quantity = _readUint16(pdu, 3);
    // pdu[5] = byte count
    final values = <int>[];
    for (var i = 0; i < quantity; i++) {
      values.add(_readUint16(pdu, 6 + i * 2));
    }
    return ModbusWriteMultipleRegistersRequest(
      startAddress: startAddress,
      values: values,
    );
  }

  // =========================================================================
  // Private helpers
  // =========================================================================

  static Uint8List _readRequest(int fc, int startAddress, int quantity) {
    final pdu = Uint8List(5);
    pdu[0] = fc;
    _writeUint16(pdu, 1, startAddress);
    _writeUint16(pdu, 3, quantity);
    return pdu;
  }

  static Uint8List _readBitsResponse(int fc, List<bool> coils) {
    final byteCount = (coils.length + 7) ~/ 8;
    final pdu = Uint8List(2 + byteCount);
    pdu[0] = fc;
    pdu[1] = byteCount;
    _packBools(pdu, 2, coils);
    return pdu;
  }

  static Uint8List _readRegistersResponse(int fc, List<int> values) {
    final byteCount = values.length * 2;
    final pdu = Uint8List(2 + byteCount);
    pdu[0] = fc;
    pdu[1] = byteCount;
    for (var i = 0; i < values.length; i++) {
      _writeUint16(pdu, 2 + i * 2, values[i]);
    }
    return pdu;
  }

  static ModbusPduResponse _decodeReadRegistersResponseImpl(Uint8List pdu) {
    final fc = pdu[0];
    final byteCount = pdu[1];
    final registerCount = byteCount ~/ 2;
    final values = <int>[];
    for (var i = 0; i < registerCount; i++) {
      values.add(_readUint16(pdu, 2 + i * 2));
    }
    return ModbusPduResponse(
      functionCode: fc,
      values: values,
    );
  }

  static ModbusPduResponse _decodeWriteResponseImpl(Uint8List pdu) {
    final fc = pdu[0];
    final address = _readUint16(pdu, 1);
    final valueOrQty = _readUint16(pdu, 3);
    return ModbusPduResponse(
      functionCode: fc,
      address: address,
      quantity: valueOrQty,
    );
  }

  /// Write a 16-bit unsigned value in big-endian to [buffer] at [offset].
  static void _writeUint16(Uint8List buffer, int offset, int value) {
    buffer[offset] = (value >> 8) & 0xFF;
    buffer[offset + 1] = value & 0xFF;
  }

  /// Read a 16-bit unsigned value in big-endian from [buffer] at [offset].
  static int _readUint16(Uint8List buffer, int offset) {
    return (buffer[offset] << 8) | buffer[offset + 1];
  }

  /// Pack a list of bools into bytes starting at [offset] in [buffer].
  /// Bit 0 of the first byte = first bool, etc.
  static void _packBools(Uint8List buffer, int offset, List<bool> bools) {
    for (var i = 0; i < bools.length; i++) {
      if (bools[i]) {
        buffer[offset + i ~/ 8] |= (1 << (i % 8));
      }
    }
  }

  /// Unpack [count] bools from bytes starting at [offset] in [buffer].
  static List<bool> _unpackBools(Uint8List buffer, int offset, int count) {
    final result = <bool>[];
    for (var i = 0; i < count; i++) {
      final byteIndex = offset + i ~/ 8;
      final bitIndex = i % 8;
      result.add((buffer[byteIndex] >> bitIndex) & 1 == 1);
    }
    return result;
  }
}
