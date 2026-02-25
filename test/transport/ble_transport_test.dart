import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/transport/ble_transport.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';

void main() {
  group('BleTransport', () {
    test('initial state is disconnected', () {
      final transport = BleTransport();
      expect(transport.isConnected, isFalse);
    });

    test('throws when connecting without device ID', () {
      final transport = BleTransport();
      expect(
        () => transport.connect(const TransportConfig()),
        throwsA(isA<StateError>()),
      );
    });

    test('throws when sending while not connected', () {
      final transport = BleTransport();
      expect(
        () => transport.sendAndReceive(Uint8List.fromList([0x01, 0x02])),
        throwsA(isA<StateError>()),
      );
    });

    test('disconnect when already disconnected does not throw', () async {
      final transport = BleTransport();
      // Should complete without error.
      await transport.disconnect();
      expect(transport.isConnected, isFalse);
    });

    test('implements ModbusTransport', () {
      final transport = BleTransport();
      expect(transport, isA<ModbusTransport>());
    });

    test('onConnectionChanged is a broadcast stream', () {
      final transport = BleTransport();
      // Should be able to listen multiple times without error.
      transport.onConnectionChanged.listen((_) {});
      transport.onConnectionChanged.listen((_) {});
    });
  });
}
