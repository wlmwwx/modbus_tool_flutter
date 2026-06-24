import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'modbus_transport.dart';
import 'udp_transport.dart';

/// RTU-over-TCP transport for Modbus Master mode.
///
/// A thin wrapper around a raw TCP connection that passes RTU-framed bytes
/// through without MBAP header parsing. The caller is responsible for encoding
/// and decoding RTU ADU frames (address + PDU + CRC16).
///
/// Unlike [TcpTransport], which extracts MBAP frames from the TCP stream, this
/// transport simply reads all available bytes within the timeout period, since
/// RTU-over-TCP has no length-prefix header.
class RtuOverTcpTransport extends ModbusTransport {
  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;
  final _connectionController = StreamController<bool>.broadcast();

  /// Buffer for incoming TCP stream data.
  final _buffer = BytesBuilder(copy: false);
  int _bufferLength = 0;

  /// Completer for the current pending request (one at a time).
  Completer<Uint8List>? _pendingCompleter;
  Timer? _frameTimer;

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
    _frameTimer?.cancel();
    _frameTimer = null;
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
      _frameTimer?.cancel();
      _frameTimer = null;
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

    // Use a short inter-frame delay to detect end-of-frame.
    // Each time new data arrives, restart the timer. When the timer fires
    // without new data, we consider the frame complete.
    _frameTimer?.cancel();
    if (_pendingCompleter != null && !_pendingCompleter!.isCompleted) {
      _frameTimer = Timer(const Duration(milliseconds: 20), _completeFrame);
    }
  }

  void _completeFrame() {
    if (_pendingCompleter == null || _pendingCompleter!.isCompleted) return;
    if (_bufferLength == 0) return;

    final frame = Uint8List.fromList(_buffer.takeBytes());
    _bufferLength = 0;
    _pendingCompleter!.complete(frame);
    _pendingCompleter = null;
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

/// RTU-over-UDP transport for Modbus Master mode.
///
/// A thin wrapper around [UdpTransport] that passes RTU-framed bytes through
/// without any framing logic. Since UDP is message-oriented, each datagram
/// is a complete RTU frame -- no inter-frame detection is needed.
class RtuOverUdpTransport extends ModbusTransport {
  final UdpTransport _inner = UdpTransport();

  @override
  bool get isConnected => _inner.isConnected;

  @override
  Stream<bool> get onConnectionChanged => _inner.onConnectionChanged;

  @override
  Future<void> connect(TransportConfig config) => _inner.connect(config);

  @override
  Future<void> disconnect() => _inner.disconnect();

  @override
  Future<Uint8List> sendAndReceive(Uint8List data, {Duration? timeout}) =>
      _inner.sendAndReceive(data, timeout: timeout);
}
