import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_exception.dart';
import 'package:modbus_tool/protocol/modbus_tcp_adu.dart';

void main() {
  group('ModbusTcpAdu', () {
    test('encode FC03 request with MBAP header', () {
      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final adu = ModbusTcpAdu.encode(transactionId: 1, unitId: 1, pdu: pdu);
      expect(
          adu,
          equals(Uint8List.fromList([
            0x00, 0x01, // Transaction ID
            0x00, 0x00, // Protocol ID
            0x00, 0x06, // Length = 1 + 5
            0x01, // Unit ID
            0x03, 0x00, 0x00, 0x00, 0x0A, // PDU
          ])));
    });

    test('decode response extracts fields', () {
      final frame = Uint8List.fromList([
        0x00, 0x01, 0x00, 0x00, 0x00, 0x17, 0x01,
        0x03, 0x14, // FC03, 20 bytes
        0x00, 0x01, 0x00, 0x02, 0x00, 0x03, 0x00, 0x04, 0x00, 0x05,
        0x00, 0x06, 0x00, 0x07, 0x00, 0x08, 0x00, 0x09, 0x00, 0x0A,
      ]);
      final result = ModbusTcpAdu.decode(frame);
      expect(result.transactionId, 1);
      expect(result.unitId, 1);
      expect(result.pdu[0], 0x03); // FC
      expect(result.pdu.length, 22); // FC + byteCount + 20 data bytes
    });

    test('encode and decode round-trip', () {
      final pdu = Uint8List.fromList([0x06, 0x00, 0x01, 0x12, 0x34]);
      final encoded =
          ModbusTcpAdu.encode(transactionId: 42, unitId: 5, pdu: pdu);
      final decoded = ModbusTcpAdu.decode(encoded);
      expect(decoded.transactionId, 42);
      expect(decoded.unitId, 5);
      expect(decoded.pdu, equals(pdu));
    });

    test('extractFrame returns null for incomplete data', () {
      final partial = Uint8List.fromList([0x00, 0x01, 0x00, 0x00]);
      expect(ModbusTcpAdu.extractFrame(partial), isNull);
    });

    test('extractFrame returns frame for complete data', () {
      final frame = Uint8List.fromList([
        0x00, 0x01, 0x00, 0x00, 0x00, 0x06, 0x01,
        0x03, 0x00, 0x00, 0x00, 0x0A,
      ]);
      final result = ModbusTcpAdu.extractFrame(frame);
      expect(result, isNotNull);
      expect(result!.transactionId, 1);
    });

    test('decode throws for too-short frame', () {
      expect(() => ModbusTcpAdu.decode(Uint8List.fromList([0x00, 0x01])),
          throwsA(isA<ModbusException>()));
    });
  });
}
