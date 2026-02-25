import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:modbus_tool/protocol/modbus_tcp_adu.dart';

import 'modbus_transport.dart';

/// TCP client transport for Modbus Master mode.
///
/// Connects to a remote Modbus TCP slave, sends requests and waits for
/// responses. Incoming TCP data is buffered and complete MBAP frames are
/// extracted using [ModbusTcpAdu.extractFrame].
class TcpTransport extends ModbusTransport {
  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;
  final _connectionController = StreamController<bool>.broadcast();

  /// Buffer for incoming TCP stream data.
  final _buffer = BytesBuilder(copy: false);
  int _bufferLength = 0;

  /// Completer for the current pending request (one at a time).
  Completer<Uint8List>? _pendingCompleter;

  bool _connected = false;

  @override
  bool get isConnected => _connected;

  @override
  Stream<bool> get onConnectionChanged => _connectionController.stream;

  @override
  Future<void> connect(TransportConfig config) async {
    if (_connected) return;

    _socket = await Socket.connect(
      config.host,
      config.port,
      timeout: config.timeout,
    );

    _connected = true;
    _connectionController.add(true);

    _subscription = _socket!.listen(
      _onData,
      onError: _onError,
      onDone: _onDone,
    );
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    await _subscription?.cancel();
    _subscription = null;
    _socket?.destroy();
    _socket = null;
    _resetBuffer();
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

    _resetBuffer();
    _pendingCompleter = Completer<Uint8List>();

    _socket!.add(data);

    final effectiveTimeout = timeout ?? const Duration(milliseconds: 1000);

    try {
      return await _pendingCompleter!.future.timeout(effectiveTimeout);
    } on TimeoutException {
      _pendingCompleter = null;
      _resetBuffer();
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _onData(Uint8List chunk) {
    _buffer.add(chunk);
    _bufferLength += chunk.length;

    _tryExtractFrame();
  }

  void _tryExtractFrame() {
    if (_pendingCompleter == null || _pendingCompleter!.isCompleted) return;
    if (_bufferLength < ModbusTcpAdu.mbapHeaderSize) return;

    final currentBytes = Uint8List.fromList(_buffer.takeBytes());
    _bufferLength = 0;

    // Check MBAP length field to determine full frame size.
    final byteData = ByteData.sublistView(currentBytes);
    final length = byteData.getUint16(4, Endian.big);
    final totalFrameSize = 6 + length;

    if (currentBytes.length >= totalFrameSize) {
      // Complete frame received.
      final frame = Uint8List.sublistView(currentBytes, 0, totalFrameSize);
      _pendingCompleter!.complete(Uint8List.fromList(frame));
      _pendingCompleter = null;

      // Put any leftover data back into the buffer.
      if (currentBytes.length > totalFrameSize) {
        final leftover =
            Uint8List.sublistView(currentBytes, totalFrameSize);
        _buffer.add(leftover);
        _bufferLength = leftover.length;
      }
    } else {
      // Not enough data yet, put it all back.
      _buffer.add(currentBytes);
      _bufferLength = currentBytes.length;
    }
  }

  void _onError(Object error) {
    _failPending(error.toString());
    _connected = false;
    _connectionController.add(false);
  }

  void _onDone() {
    _failPending('Connection closed by remote');
    _connected = false;
    _connectionController.add(false);
  }

  void _failPending(String reason) {
    if (_pendingCompleter != null && !_pendingCompleter!.isCompleted) {
      _pendingCompleter!.completeError(StateError(reason));
      _pendingCompleter = null;
    }
  }

  void _resetBuffer() {
    _buffer.takeBytes(); // discard
    _bufferLength = 0;
  }
}

/// TCP server transport for Modbus Slave mode.
///
/// Binds a [ServerSocket] and accepts incoming connections. Each connected
/// client is identified by `host:port`. Incoming data is forwarded via the
/// [onRequest] stream. Responses are sent back through [sendResponse].
class TcpServerTransport extends ModbusServerTransport {
  ServerSocket? _serverSocket;
  final _clients = <String, Socket>{};
  final _clientSubscriptions = <String, StreamSubscription<Uint8List>>{};
  final _requestController =
      StreamController<(String, Uint8List)>.broadcast();
  bool _listening = false;

  @override
  bool get isListening => _listening;

  /// The actual port the server is bound to. Useful when binding to port 0.
  int get port {
    if (_serverSocket == null) {
      throw StateError('Server not started');
    }
    return _serverSocket!.port;
  }

  @override
  Stream<(String clientId, Uint8List data)> get onRequest =>
      _requestController.stream;

  @override
  Future<void> start(TransportConfig config) async {
    if (_listening) return;

    _serverSocket = await ServerSocket.bind(config.host, config.port);
    _listening = true;

    _serverSocket!.listen(
      _onClientConnected,
      onError: (error) {
        // Server socket error; stop listening.
        _listening = false;
      },
      onDone: () {
        _listening = false;
      },
    );
  }

  @override
  Future<void> stop() async {
    _listening = false;

    // Cancel all client subscriptions and close sockets.
    for (final sub in _clientSubscriptions.values) {
      await sub.cancel();
    }
    _clientSubscriptions.clear();

    for (final socket in _clients.values) {
      socket.destroy();
    }
    _clients.clear();

    await _serverSocket?.close();
    _serverSocket = null;
    _requestController.close();
  }

  @override
  Future<void> sendResponse(String clientId, Uint8List data) async {
    final socket = _clients[clientId];
    if (socket == null) {
      throw StateError('No client with id: $clientId');
    }
    socket.add(data);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _onClientConnected(Socket client) {
    final clientId =
        '${client.remoteAddress.address}:${client.remotePort}';

    _clients[clientId] = client;

    _clientSubscriptions[clientId] = client.listen(
      (Uint8List data) {
        _requestController.add((clientId, Uint8List.fromList(data)));
      },
      onError: (error) {
        _removeClient(clientId);
      },
      onDone: () {
        _removeClient(clientId);
      },
    );
  }

  void _removeClient(String clientId) {
    _clientSubscriptions[clientId]?.cancel();
    _clientSubscriptions.remove(clientId);
    _clients[clientId]?.destroy();
    _clients.remove(clientId);
  }
}
