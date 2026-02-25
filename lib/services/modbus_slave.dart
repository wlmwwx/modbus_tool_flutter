import 'dart:async';
import 'dart:typed_data';

import '../protocol/modbus_pdu.dart';
import '../protocol/modbus_tcp_adu.dart';
import '../protocol/modbus_rtu_adu.dart';
import '../transport/modbus_transport.dart';
import '../models/log_entry.dart';
import 'modbus_master.dart' show AduType;

// ---------------------------------------------------------------------------
// ModbusSlave — data store + request processor
// ---------------------------------------------------------------------------

/// A Modbus slave that holds data areas (coils, discrete inputs, input
/// registers, holding registers) and processes incoming Modbus PDU requests.
class ModbusSlave {
  final int slaveId;

  // Data areas
  final List<bool> _coils;
  final List<bool> _discreteInputs;
  final List<int> _inputRegisters; // 16-bit values
  final List<int> _holdingRegisters; // 16-bit values

  // Callbacks for UI notification
  void Function(int address, List<int> values)? onHoldingRegistersWritten;
  void Function(int address, List<bool> values)? onCoilsWritten;
  void Function(Uint8List request, Uint8List response)? onRequestProcessed;

  ModbusSlave({
    required this.slaveId,
    int coilCount = 1000,
    int discreteInputCount = 1000,
    int inputRegisterCount = 1000,
    int holdingRegisterCount = 1000,
  })  : _coils = List.filled(coilCount, false),
        _discreteInputs = List.filled(discreteInputCount, false),
        _inputRegisters = List.filled(inputRegisterCount, 0),
        _holdingRegisters = List.filled(holdingRegisterCount, 0);

  /// Process an incoming Modbus request PDU, return response PDU.
  Uint8List processRequest(Uint8List requestPdu) {
    final fc = requestPdu[0];
    try {
      final Uint8List response;
      switch (fc) {
        case 0x01:
          response = _handleReadCoils(requestPdu);
          break;
        case 0x02:
          response = _handleReadDiscreteInputs(requestPdu);
          break;
        case 0x03:
          response = _handleReadHoldingRegisters(requestPdu);
          break;
        case 0x04:
          response = _handleReadInputRegisters(requestPdu);
          break;
        case 0x05:
          response = _handleWriteSingleCoil(requestPdu);
          break;
        case 0x06:
          response = _handleWriteSingleRegister(requestPdu);
          break;
        case 0x0F:
          response = _handleWriteMultipleCoils(requestPdu);
          break;
        case 0x10:
          response = _handleWriteMultipleRegisters(requestPdu);
          break;
        default:
          response = ModbusPdu.exceptionResponse(fc, 0x01); // Illegal function
      }
      onRequestProcessed?.call(requestPdu, response);
      return response;
    } catch (e) {
      final response =
          ModbusPdu.exceptionResponse(fc, 0x04); // Slave device failure
      onRequestProcessed?.call(requestPdu, response);
      return response;
    }
  }

  // =========================================================================
  // Read handlers
  // =========================================================================

  Uint8List _handleReadCoils(Uint8List pdu) {
    final req = ModbusPdu.decodeReadRequest(pdu);
    if (req.startAddress + req.quantity > _coils.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    final coils =
        _coils.sublist(req.startAddress, req.startAddress + req.quantity);
    return ModbusPdu.readCoilsResponse(coils);
  }

  Uint8List _handleReadDiscreteInputs(Uint8List pdu) {
    final req = ModbusPdu.decodeReadRequest(pdu);
    if (req.startAddress + req.quantity > _discreteInputs.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    final inputs = _discreteInputs.sublist(
        req.startAddress, req.startAddress + req.quantity);
    return ModbusPdu.readDiscreteInputsResponse(inputs);
  }

  Uint8List _handleReadHoldingRegisters(Uint8List pdu) {
    final req = ModbusPdu.decodeReadRequest(pdu);
    if (req.startAddress + req.quantity > _holdingRegisters.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    final values = _holdingRegisters.sublist(
        req.startAddress, req.startAddress + req.quantity);
    return ModbusPdu.readHoldingRegistersResponse(values);
  }

  Uint8List _handleReadInputRegisters(Uint8List pdu) {
    final req = ModbusPdu.decodeReadRequest(pdu);
    if (req.startAddress + req.quantity > _inputRegisters.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    final values = _inputRegisters.sublist(
        req.startAddress, req.startAddress + req.quantity);
    return ModbusPdu.readInputRegistersResponse(values);
  }

  // =========================================================================
  // Write handlers
  // =========================================================================

  Uint8List _handleWriteSingleCoil(Uint8List pdu) {
    final req = ModbusPdu.decodeWriteSingleCoilRequest(pdu);
    if (req.address >= _coils.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    _coils[req.address] = req.value;
    onCoilsWritten?.call(req.address, [req.value]);
    return ModbusPdu.writeSingleCoilResponse(req.address, req.value);
  }

  Uint8List _handleWriteSingleRegister(Uint8List pdu) {
    final req = ModbusPdu.decodeWriteSingleRegisterRequest(pdu);
    if (req.address >= _holdingRegisters.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    _holdingRegisters[req.address] = req.value;
    onHoldingRegistersWritten?.call(req.address, [req.value]);
    return ModbusPdu.writeSingleRegisterResponse(req.address, req.value);
  }

  Uint8List _handleWriteMultipleCoils(Uint8List pdu) {
    final req = ModbusPdu.decodeWriteMultipleCoilsRequest(pdu);
    if (req.startAddress + req.values.length > _coils.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    for (var i = 0; i < req.values.length; i++) {
      _coils[req.startAddress + i] = req.values[i];
    }
    onCoilsWritten?.call(req.startAddress, req.values);
    return ModbusPdu.writeMultipleCoilsResponse(
        req.startAddress, req.values.length);
  }

  Uint8List _handleWriteMultipleRegisters(Uint8List pdu) {
    final req = ModbusPdu.decodeWriteMultipleRegistersRequest(pdu);
    if (req.startAddress + req.values.length > _holdingRegisters.length) {
      return ModbusPdu.exceptionResponse(pdu[0], 0x02);
    }
    for (var i = 0; i < req.values.length; i++) {
      _holdingRegisters[req.startAddress + i] = req.values[i];
    }
    onHoldingRegistersWritten?.call(req.startAddress, req.values);
    return ModbusPdu.writeMultipleRegistersResponse(
        req.startAddress, req.values.length);
  }

  // =========================================================================
  // Public data access (for UI editing)
  // =========================================================================

  // -- Holding Registers --

  void setHoldingRegister(int address, int value) {
    _holdingRegisters[address] = value & 0xFFFF;
  }

  void setHoldingRegisters(int startAddress, List<int> values) {
    for (var i = 0; i < values.length; i++) {
      _holdingRegisters[startAddress + i] = values[i] & 0xFFFF;
    }
  }

  int getHoldingRegister(int address) => _holdingRegisters[address];

  List<int> getHoldingRegisters(int startAddress, int count) {
    return _holdingRegisters.sublist(startAddress, startAddress + count);
  }

  // -- Coils --

  void setCoil(int address, bool value) {
    _coils[address] = value;
  }

  void setCoils(int startAddress, List<bool> values) {
    for (var i = 0; i < values.length; i++) {
      _coils[startAddress + i] = values[i];
    }
  }

  bool getCoil(int address) => _coils[address];

  List<bool> getCoils(int startAddress, int count) {
    return _coils.sublist(startAddress, startAddress + count);
  }

  // -- Discrete Inputs --

  void setDiscreteInput(int address, bool value) {
    _discreteInputs[address] = value;
  }

  void setDiscreteInputs(int startAddress, List<bool> values) {
    for (var i = 0; i < values.length; i++) {
      _discreteInputs[startAddress + i] = values[i];
    }
  }

  bool getDiscreteInput(int address) => _discreteInputs[address];

  List<bool> getDiscreteInputs(int startAddress, int count) {
    return _discreteInputs.sublist(startAddress, startAddress + count);
  }

  // -- Input Registers --

  void setInputRegister(int address, int value) {
    _inputRegisters[address] = value & 0xFFFF;
  }

  void setInputRegisters(int startAddress, List<int> values) {
    for (var i = 0; i < values.length; i++) {
      _inputRegisters[startAddress + i] = values[i] & 0xFFFF;
    }
  }

  int getInputRegister(int address) => _inputRegisters[address];

  List<int> getInputRegisters(int startAddress, int count) {
    return _inputRegisters.sublist(startAddress, startAddress + count);
  }
}

// ---------------------------------------------------------------------------
// SlaveServer — listens for connections and dispatches requests
// ---------------------------------------------------------------------------

/// Listens for incoming Modbus connections via a [ModbusServerTransport] and
/// dispatches requests to the appropriate [ModbusSlave] based on the slave
/// address in the ADU.
class SlaveServer {
  final Map<int, ModbusSlave> slaves;
  final ModbusServerTransport serverTransport;
  final AduType aduType;
  StreamSubscription<(String, Uint8List)>? _requestSubscription;

  /// Logging callback.
  void Function(LogEntry entry)? onLog;

  /// Statistics.
  int requestCount = 0;
  int errorCount = 0;

  SlaveServer({
    required this.slaves,
    required this.serverTransport,
    this.aduType = AduType.tcp,
  });

  Future<void> start(TransportConfig config) async {
    await serverTransport.start(config);
    _requestSubscription = serverTransport.onRequest.listen(_handleRequest);
  }

  /// Subscribe to an already-started transport without calling start again.
  void startProcessing() {
    _requestSubscription?.cancel();
    _requestSubscription = serverTransport.onRequest.listen(_handleRequest);
  }

  void _handleRequest((String clientId, Uint8List data) request) {
    final (clientId, rawData) = request;
    requestCount++;

    // Log incoming
    onLog?.call(LogEntry(
      timestamp: DateTime.now(),
      direction: LogDirection.rx,
      data: rawData.toList(),
    ));

    try {
      // Decode ADU to extract slave address + PDU
      final int targetSlaveId;
      final Uint8List requestPdu;
      final int? transactionId;

      if (aduType == AduType.tcp) {
        final frame = ModbusTcpAdu.decode(rawData);
        targetSlaveId = frame.unitId;
        requestPdu = frame.pdu;
        transactionId = frame.transactionId;
      } else {
        final frame = ModbusRtuAdu.decode(rawData);
        targetSlaveId = frame.slaveAddress;
        requestPdu = frame.pdu;
        transactionId = null;
      }

      // Find matching slave
      final slave = slaves[targetSlaveId];
      if (slave == null) {
        // No matching slave, ignore request
        return;
      }

      // Process request
      final responsePdu = slave.processRequest(requestPdu);

      // Encode response ADU
      final Uint8List responseFrame;
      if (aduType == AduType.tcp) {
        responseFrame = ModbusTcpAdu.encode(
          transactionId: transactionId!,
          unitId: targetSlaveId,
          pdu: responsePdu,
        );
      } else {
        responseFrame = ModbusRtuAdu.encode(
          slaveAddress: targetSlaveId,
          pdu: responsePdu,
        );
      }

      // Log outgoing
      onLog?.call(LogEntry(
        timestamp: DateTime.now(),
        direction: LogDirection.tx,
        data: responseFrame.toList(),
      ));

      // Send response
      serverTransport.sendResponse(clientId, responseFrame);
    } catch (e) {
      errorCount++;
      onLog?.call(LogEntry(
        timestamp: DateTime.now(),
        direction: LogDirection.error,
        data: rawData.toList(),
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> stop() async {
    await _requestSubscription?.cancel();
    _requestSubscription = null;
    await serverTransport.stop();
  }
}
