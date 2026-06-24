import 'dart:async';
import 'dart:typed_data';

import '../protocol/modbus_pdu.dart';
import '../protocol/modbus_tcp_adu.dart';
import '../protocol/modbus_rtu_adu.dart';
import '../protocol/modbus_exception.dart';
import '../transport/modbus_transport.dart';
import '../models/log_entry.dart';

export '../transport/modbus_transport.dart' show AduType;

class ModbusMaster {
  final ModbusTransport transport;
  final AduType aduType;
  int _transactionId = 0;

  /// Callback for logging raw frames.
  void Function(LogEntry entry)? onLog;

  ModbusMaster({
    required this.transport,
    this.aduType = AduType.tcp,
  });

  /// Read Coils (FC01).
  Future<List<bool>> readCoils({
    required int slaveId,
    required int startAddress,
    required int quantity,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.readCoilsRequest(startAddress, quantity);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    _checkExceptionPdu(responsePdu);
    final result = ModbusPdu.decodeReadCoilsResponse(responsePdu, quantity);
    return result.coils!;
  }

  /// Read Discrete Inputs (FC02).
  Future<List<bool>> readDiscreteInputs({
    required int slaveId,
    required int startAddress,
    required int quantity,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.readDiscreteInputsRequest(startAddress, quantity);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    _checkExceptionPdu(responsePdu);
    final result = ModbusPdu.decodeReadCoilsResponse(responsePdu, quantity);
    return result.coils!;
  }

  /// Read Holding Registers (FC03).
  Future<List<int>> readHoldingRegisters({
    required int slaveId,
    required int startAddress,
    required int quantity,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.readHoldingRegistersRequest(startAddress, quantity);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    _checkExceptionPdu(responsePdu);
    final result = ModbusPdu.decodeReadRegistersResponse(responsePdu);
    return result.values!;
  }

  /// Read Input Registers (FC04).
  Future<List<int>> readInputRegisters({
    required int slaveId,
    required int startAddress,
    required int quantity,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.readInputRegistersRequest(startAddress, quantity);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    _checkExceptionPdu(responsePdu);
    final result = ModbusPdu.decodeReadRegistersResponse(responsePdu);
    return result.values!;
  }

  /// Write Single Coil (FC05).
  Future<void> writeSingleCoil({
    required int slaveId,
    required int address,
    required bool value,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.writeSingleCoilRequest(address, value);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    final result = ModbusPdu.decodeResponse(responsePdu);
    _checkException(result);
  }

  /// Write Single Register (FC06).
  Future<void> writeSingleRegister({
    required int slaveId,
    required int address,
    required int value,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.writeSingleRegisterRequest(address, value);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    final result = ModbusPdu.decodeResponse(responsePdu);
    _checkException(result);
  }

  /// Write Multiple Coils (FC15).
  Future<void> writeMultipleCoils({
    required int slaveId,
    required int startAddress,
    required List<bool> values,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.writeMultipleCoilsRequest(startAddress, values);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    final result = ModbusPdu.decodeResponse(responsePdu);
    _checkException(result);
  }

  /// Write Multiple Registers (FC16).
  Future<void> writeMultipleRegisters({
    required int slaveId,
    required int startAddress,
    required List<int> values,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.writeMultipleRegistersRequest(startAddress, values);
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    final result = ModbusPdu.decodeResponse(responsePdu);
    _checkException(result);
  }

  /// Internal: wrap PDU in ADU, send via transport, unwrap response.
  Future<Uint8List> _sendRequest(int slaveId, Uint8List pdu,
      {Duration? timeout}) async {
    final Uint8List frame;
    if (aduType == AduType.tcp) {
      frame = ModbusTcpAdu.encode(
        transactionId: _transactionId = (_transactionId + 1) & 0xFFFF,
        unitId: slaveId,
        pdu: pdu,
      );
    } else {
      frame = ModbusRtuAdu.encode(slaveAddress: slaveId, pdu: pdu);
    }

    // Log outgoing frame.
    onLog?.call(LogEntry(
      timestamp: DateTime.now(),
      direction: LogDirection.tx,
      data: frame.toList(),
    ));

    try {
      final responseFrame =
          await transport.sendAndReceive(frame, timeout: timeout);

      // Log incoming frame.
      onLog?.call(LogEntry(
        timestamp: DateTime.now(),
        direction: LogDirection.rx,
        data: responseFrame.toList(),
      ));

      // Unwrap ADU to get PDU.
      if (aduType == AduType.tcp) {
        return ModbusTcpAdu.decode(responseFrame).pdu;
      } else {
        return ModbusRtuAdu.decode(responseFrame).pdu;
      }
    } catch (e) {
      onLog?.call(LogEntry(
        timestamp: DateTime.now(),
        direction: LogDirection.error,
        data: frame.toList(),
        errorMessage: e.toString(),
      ));
      rethrow;
    }
  }

  void _checkException(ModbusPduResponse result) {
    if (result.isException) {
      throw ModbusException(
        functionCode: result.functionCode,
        exceptionCode: result.exceptionCode!,
      );
    }
  }

  /// Check raw PDU for exception response before specialized decoding.
  void _checkExceptionPdu(Uint8List pdu) {
    if (pdu.isNotEmpty && (pdu[0] & 0x80) != 0) {
      final originalFc = pdu[0] & 0x7F;
      final exCode = pdu.length > 1 ? pdu[1] : 0;
      throw ModbusException(
        functionCode: originalFc,
        exceptionCode: exCode,
      );
    }
  }
}
