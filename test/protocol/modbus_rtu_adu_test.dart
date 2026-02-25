import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_crc16.dart';
import 'package:modbus_tool/protocol/modbus_exception.dart';
import 'package:modbus_tool/protocol/modbus_rtu_adu.dart';

void main() {
  group('ModbusRtuAdu', () {
    test('encode adds address and CRC', () {
      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final adu = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);
      expect(adu.length, 8); // 1 addr + 5 PDU + 2 CRC
      expect(adu[0], 1);
      expect(adu.sublist(1, 6), equals(pdu));
      // Verify CRC is valid
      expect(ModbusCrc16.verify(adu), isTrue);
    });

    test('decode extracts address and PDU', () {
      // Build valid frame
      final pdu = Uint8List.fromList([0x03, 0x04, 0x00, 0x01, 0x00, 0x02]);
      final frame = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);
      final result = ModbusRtuAdu.decode(frame);
      expect(result.slaveAddress, 1);
      expect(result.pdu, equals(pdu));
    });

    test('encode and decode round-trip', () {
      final pdu = Uint8List.fromList([0x06, 0x00, 0x01, 0x12, 0x34]);
      final encoded = ModbusRtuAdu.encode(slaveAddress: 5, pdu: pdu);
      final decoded = ModbusRtuAdu.decode(encoded);
      expect(decoded.slaveAddress, 5);
      expect(decoded.pdu, equals(pdu));
    });

    test('decode throws on bad CRC', () {
      final badFrame = Uint8List.fromList(
          [0x01, 0x03, 0x04, 0x00, 0x01, 0x00, 0x02, 0xFF, 0xFF]);
      expect(
          () => ModbusRtuAdu.decode(badFrame), throwsA(isA<ModbusException>()));
    });

    test('decode throws on too-short frame', () {
      final shortFrame = Uint8List.fromList([0x01, 0x03]);
      expect(() => ModbusRtuAdu.decode(shortFrame),
          throwsA(isA<ModbusException>()));
    });
  });
}
