import 'dart:async';
import 'dart:typed_data';

/// Connection parameters for all transport types.
class TransportConfig {
  final String host;
  final int port;
  final Duration timeout;
  final bool autoReconnect;

  // BLE-specific
  final String? bleDeviceId;
  final String? bleServiceUuid;
  final String? bleCharUuid;

  const TransportConfig({
    this.host = '192.168.1.1',
    this.port = 502,
    this.timeout = const Duration(milliseconds: 1000),
    this.autoReconnect = true,
    this.bleDeviceId,
    this.bleServiceUuid,
    this.bleCharUuid,
  });
}

/// ADU framing type: TCP (MBAP header) or RTU (address + CRC16).
enum AduType { tcp, rtu }

/// Abstract transport interface for Modbus communication.
///
/// Master mode uses [sendAndReceive]. Slave mode uses
/// [ModbusServerTransport.onRequest] + [ModbusServerTransport.sendResponse].
abstract class ModbusTransport {
  /// Connect as a client (for Master mode).
  Future<void> connect(TransportConfig config);

  /// Disconnect / stop.
  Future<void> disconnect();

  /// Send data and wait for response (Master mode - request/response).
  Future<Uint8List> sendAndReceive(Uint8List data, {Duration? timeout});

  /// Whether connected.
  bool get isConnected;

  /// Stream of connection state changes.
  Stream<bool> get onConnectionChanged;
}

/// Abstract server transport for Slave mode.
///
/// Listens for incoming connections/data and allows sending responses.
abstract class ModbusServerTransport {
  /// Start listening on a port.
  Future<void> start(TransportConfig config);

  /// Stop listening.
  Future<void> stop();

  /// Whether listening.
  bool get isListening;

  /// Stream of incoming requests: (clientId, rawData).
  Stream<(String clientId, Uint8List data)> get onRequest;

  /// Send response to a specific client.
  Future<void> sendResponse(String clientId, Uint8List data);
}
