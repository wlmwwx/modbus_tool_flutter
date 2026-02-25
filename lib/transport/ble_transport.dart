import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'modbus_transport.dart';

/// BLE client transport for Modbus Master mode.
///
/// Uses `flutter_blue_plus` to connect to a BLE-to-RS485 adapter (e.g.
/// BLE-485 devices). The typical flow is:
///
/// 1. Connect to a known BLE device by device ID.
/// 2. Discover GATT services.
/// 3. Find the UART-like service/characteristic (configurable UUID; common
///    defaults are Service FFE0 and Characteristic FFE1).
/// 4. Write RTU frames to the write characteristic.
/// 5. Listen for notifications on the read characteristic for responses.
///
/// There is no `BleServerTransport` for Slave mode. Acting as a BLE peripheral
/// (GATT server) from a phone is complex and rarely needed for Modbus use
/// cases.
class BleTransport implements ModbusTransport {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _writeChar;
  BluetoothCharacteristic? _readChar;
  StreamSubscription<List<int>>? _notifySubscription;
  bool _connected = false;
  final _connectionController = StreamController<bool>.broadcast();

  // For request/response pattern.
  Completer<Uint8List>? _responseCompleter;
  final List<int> _buffer = [];
  Timer? _frameTimer;

  @override
  bool get isConnected => _connected;

  @override
  Stream<bool> get onConnectionChanged => _connectionController.stream;

  @override
  Future<void> connect(TransportConfig config) async {
    if (config.bleDeviceId == null) {
      throw StateError('BLE device ID is required');
    }

    // Connect to device.
    _device = BluetoothDevice.fromId(config.bleDeviceId!);
    await _device!.connect(timeout: config.timeout);

    // Discover services.
    final services = await _device!.discoverServices();

    // Find the target service and characteristics.
    final serviceUuid = config.bleServiceUuid ?? 'ffe0';
    final charUuid = config.bleCharUuid ?? 'ffe1';

    BluetoothService? targetService;
    for (final service in services) {
      if (service.uuid
          .toString()
          .toLowerCase()
          .contains(serviceUuid.toLowerCase())) {
        targetService = service;
        break;
      }
    }
    if (targetService == null) {
      throw StateError('BLE service $serviceUuid not found');
    }

    // Find characteristic. Many BLE-UART adapters use the same UUID for
    // read/write.
    for (final char in targetService.characteristics) {
      if (char.uuid
          .toString()
          .toLowerCase()
          .contains(charUuid.toLowerCase())) {
        if (char.properties.write || char.properties.writeWithoutResponse) {
          _writeChar = char;
        }
        if (char.properties.notify) {
          _readChar = char;
        }
        // If same char has both, use it for both.
        _writeChar ??= _readChar;
        _readChar ??= _writeChar;
      }
    }

    if (_writeChar == null || _readChar == null) {
      throw StateError('BLE characteristic $charUuid not found');
    }

    // Enable notifications.
    await _readChar!.setNotifyValue(true);
    _notifySubscription = _readChar!.onValueReceived.listen(_onDataReceived);

    _connected = true;
    _connectionController.add(true);
  }

  @override
  Future<Uint8List> sendAndReceive(Uint8List data, {Duration? timeout}) async {
    if (!_connected || _writeChar == null) {
      throw StateError('Not connected');
    }

    _buffer.clear();
    _responseCompleter = Completer<Uint8List>();

    // BLE MTU is typically 20 bytes (default). May need chunking.
    // Most BLE-485 adapters handle this, but chunk if needed.
    final mtu = _device?.mtuNow ?? 20;
    final chunkSize = mtu - 3; // ATT header overhead

    if (data.length <= chunkSize) {
      await _writeChar!.write(
        data.toList(),
        withoutResponse: _writeChar!.properties.writeWithoutResponse,
      );
    } else {
      // Chunk the data for large frames.
      for (var i = 0; i < data.length; i += chunkSize) {
        final end =
            (i + chunkSize > data.length) ? data.length : i + chunkSize;
        await _writeChar!.write(
          data.sublist(i, end).toList(),
          withoutResponse: _writeChar!.properties.writeWithoutResponse,
        );
      }
    }

    final effectiveTimeout = timeout ?? const Duration(milliseconds: 1000);
    return _responseCompleter!.future.timeout(effectiveTimeout, onTimeout: () {
      _buffer.clear();
      throw TimeoutException('BLE response timeout', effectiveTimeout);
    });
  }

  @override
  Future<void> disconnect() async {
    _frameTimer?.cancel();
    if (_responseCompleter != null && !_responseCompleter!.isCompleted) {
      _responseCompleter!.completeError(StateError('Disconnected'));
      _responseCompleter = null;
    }
    await _notifySubscription?.cancel();
    _notifySubscription = null;
    if (_device != null) {
      await _device!.disconnect();
    }
    _connected = false;
    _connectionController.add(false);
    _connectionController.close();
    _device = null;
    _writeChar = null;
    _readChar = null;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _onDataReceived(List<int> data) {
    // BLE may fragment data across multiple notifications. Buffer incoming
    // data and use a small timer to detect frame boundaries.
    _buffer.addAll(data);
    _frameTimer?.cancel();
    _frameTimer = Timer(const Duration(milliseconds: 50), () {
      if (_responseCompleter != null && !_responseCompleter!.isCompleted) {
        _responseCompleter!.complete(Uint8List.fromList(_buffer));
        _buffer.clear();
      }
    });
  }
}

/// Static helper for BLE device scanning.
class BleScanner {
  /// Scan for BLE devices for the given duration.
  static Stream<ScanResult> scan({
    Duration timeout = const Duration(seconds: 4),
  }) {
    FlutterBluePlus.startScan(timeout: timeout);
    return FlutterBluePlus.scanResults.expand((results) => results);
  }

  /// Stop an in-progress scan.
  static Future<void> stopScan() => FlutterBluePlus.stopScan();
}
