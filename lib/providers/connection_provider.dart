import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/connection_config.dart';
import '../transport/modbus_transport.dart';
import '../transport/tcp_transport.dart';
import '../transport/udp_transport.dart';
import '../transport/rtu_over_tcp_transport.dart';
import '../transport/ble_transport.dart';

enum ConnectionStatus { disconnected, connecting, connected, error }

class ConnectionState {
  final ConnectionStatus status;
  final ConnectionConfig? config;
  final String? errorMessage;

  const ConnectionState({
    this.status = ConnectionStatus.disconnected,
    this.config,
    this.errorMessage,
  });

  ConnectionState copyWith({
    ConnectionStatus? status,
    ConnectionConfig? config,
    String? errorMessage,
  }) =>
      ConnectionState(
        status: status ?? this.status,
        config: config ?? this.config,
        errorMessage: errorMessage,
      );
}

class ConnectionNotifier extends StateNotifier<ConnectionState> {
  ModbusTransport? _clientTransport;
  ModbusServerTransport? _serverTransport;

  ConnectionNotifier() : super(const ConnectionState());

  ModbusTransport? get clientTransport => _clientTransport;
  ModbusServerTransport? get serverTransport => _serverTransport;

  Future<void> connectAsClient(ConnectionConfig config) async {
    state = state.copyWith(status: ConnectionStatus.connecting, config: config);
    try {
      _clientTransport = _createClientTransport(config.type);
      await _clientTransport!.connect(_toTransportConfig(config));
      state = state.copyWith(status: ConnectionStatus.connected);
    } catch (e) {
      state = state.copyWith(
        status: ConnectionStatus.error,
        errorMessage: e.toString(),
      );
      _clientTransport = null;
    }
  }

  Future<void> startAsServer(ConnectionConfig config) async {
    state = state.copyWith(status: ConnectionStatus.connecting, config: config);
    try {
      _serverTransport = _createServerTransport(config.type);
      await _serverTransport!.start(_toTransportConfig(config));
      state = state.copyWith(status: ConnectionStatus.connected);
    } catch (e) {
      state = state.copyWith(
        status: ConnectionStatus.error,
        errorMessage: e.toString(),
      );
      _serverTransport = null;
    }
  }

  Future<void> disconnect() async {
    await _clientTransport?.disconnect();
    await _serverTransport?.stop();
    _clientTransport = null;
    _serverTransport = null;
    state = const ConnectionState();
  }

  ModbusTransport _createClientTransport(ConnectionType type) {
    switch (type) {
      case ConnectionType.tcp:
        return TcpTransport();
      case ConnectionType.udp:
        return UdpTransport();
      case ConnectionType.rtuOverTcp:
        return RtuOverTcpTransport();
      case ConnectionType.rtuOverUdp:
        return RtuOverUdpTransport();
      case ConnectionType.ble:
        return BleTransport();
    }
  }

  ModbusServerTransport _createServerTransport(ConnectionType type) {
    switch (type) {
      case ConnectionType.tcp:
        return TcpServerTransport();
      case ConnectionType.udp:
        return UdpServerTransport();
      case ConnectionType.rtuOverTcp:
        return TcpServerTransport(); // RTU framing handled by SlaveServer
      case ConnectionType.rtuOverUdp:
        return UdpServerTransport();
      case ConnectionType.ble:
        throw UnsupportedError('BLE Slave mode not supported');
    }
  }

  TransportConfig _toTransportConfig(ConnectionConfig config) {
    return TransportConfig(
      host: config.host,
      port: config.port,
      timeout: Duration(milliseconds: config.timeoutMs),
      autoReconnect: config.autoReconnect,
      bleDeviceId: config.bleDeviceId,
      bleServiceUuid: config.bleServiceUuid,
      bleCharUuid: config.bleCharUuid,
    );
  }
}

final connectionProvider =
    StateNotifierProvider<ConnectionNotifier, ConnectionState>((ref) {
  return ConnectionNotifier();
});
