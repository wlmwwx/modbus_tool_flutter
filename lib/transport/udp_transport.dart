import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'modbus_transport.dart';

/// UDP client transport for Modbus Master mode.
///
/// Binds a [RawDatagramSocket] to a local ephemeral port, sends datagrams to
/// the configured remote host:port, and waits for a response datagram.
class UdpTransport extends ModbusTransport {
  RawDatagramSocket? _socket;
  StreamSubscription<RawSocketEvent>? _subscription;
  final _connectionController = StreamController<bool>.broadcast();

  String? _remoteHost;
  int? _remotePort;
  bool _connected = false;

  /// Completer for the current pending request (one at a time).
  Completer<Uint8List>? _pendingCompleter;

  @override
  bool get isConnected => _connected;

  @override
  Stream<bool> get onConnectionChanged => _connectionController.stream;

  @override
  Future<void> connect(TransportConfig config) async {
    if (_connected) return;

    _remoteHost = config.host;
    _remotePort = config.port;

    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    _subscription = _socket!.listen(_onEvent);

    _connected = true;
    _connectionController.add(true);
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    await _subscription?.cancel();
    _subscription = null;
    _socket?.close();
    _socket = null;
    _remoteHost = null;
    _remotePort = null;
    _failPending('Disconnected');
    _connectionController.add(false);
    _connectionController.close();
  }

  @override
  Future<Uint8List> sendAndReceive(Uint8List data, {Duration? timeout}) async {
    if (!_connected || _socket == null) {
      throw StateError('Not connected');
    }

    if (_pendingCompleter != null && !_pendingCompleter!.isCompleted) {
      throw StateError('A request is already pending');
    }

    _pendingCompleter = Completer<Uint8List>();

    _socket!.send(data, InternetAddress(_remoteHost!), _remotePort!);

    final effectiveTimeout = timeout ?? const Duration(milliseconds: 1000);

    try {
      return await _pendingCompleter!.future.timeout(effectiveTimeout);
    } on TimeoutException {
      _pendingCompleter = null;
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _onEvent(RawSocketEvent event) {
    if (event == RawSocketEvent.read) {
      final datagram = _socket?.receive();
      if (datagram != null &&
          _pendingCompleter != null &&
          !_pendingCompleter!.isCompleted) {
        _pendingCompleter!.complete(Uint8List.fromList(datagram.data));
        _pendingCompleter = null;
      }
    }
  }

  void _failPending(String reason) {
    if (_pendingCompleter != null && !_pendingCompleter!.isCompleted) {
      _pendingCompleter!.completeError(StateError(reason));
      _pendingCompleter = null;
    }
  }
}

/// UDP server transport for Modbus Slave mode.
///
/// Binds a [RawDatagramSocket] on the configured port and listens for incoming
/// datagrams. Each datagram is emitted via [onRequest] with a clientId of
/// `host:port` (the sender's address). Responses are sent back to the parsed
/// address using [sendResponse].
class UdpServerTransport extends ModbusServerTransport {
  RawDatagramSocket? _socket;
  StreamSubscription<RawSocketEvent>? _subscription;
  final _requestController =
      StreamController<(String, Uint8List)>.broadcast();
  bool _listening = false;

  @override
  bool get isListening => _listening;

  /// The actual port the server is bound to. Useful when binding to port 0.
  int get port {
    if (_socket == null) {
      throw StateError('Server not started');
    }
    return _socket!.port;
  }

  @override
  Stream<(String clientId, Uint8List data)> get onRequest =>
      _requestController.stream;

  @override
  Future<void> start(TransportConfig config) async {
    if (_listening) return;

    _socket = await RawDatagramSocket.bind(config.host, config.port);
    _listening = true;

    _subscription = _socket!.listen(_onEvent);
  }

  @override
  Future<void> stop() async {
    _listening = false;
    await _subscription?.cancel();
    _subscription = null;
    _socket?.close();
    _socket = null;
    _requestController.close();
  }

  @override
  Future<void> sendResponse(String clientId, Uint8List data) async {
    if (_socket == null) {
      throw StateError('Server not started');
    }

    final parts = clientId.split(':');
    if (parts.length != 2) {
      throw ArgumentError('Invalid clientId format: $clientId');
    }

    final host = parts[0];
    final port = int.parse(parts[1]);

    _socket!.send(data, InternetAddress(host), port);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _onEvent(RawSocketEvent event) {
    if (event == RawSocketEvent.read) {
      final datagram = _socket?.receive();
      if (datagram != null) {
        final clientId =
            '${datagram.address.address}:${datagram.port}';
        _requestController.add((clientId, Uint8List.fromList(datagram.data)));
      }
    }
  }
}
