import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_crc16.dart';

void main() {
  group('ModbusCrc16', () {
    test('known CRC16 for FC03 request: slave 1, read holding registers 0-9',
        () {
      // Frame: 01 03 00 00 00 0A -> CRC should be C5 CD
      final data = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0A]);
      final crc = ModbusCrc16.calculate(data);
      // CRC value: low byte=0xC5, high byte=0xCD -> int value = 0xCDC5
      expect(crc, 0xCDC5);
    });

    test('appendCrc produces correct frame', () {
      final data = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0A]);
      final frame = ModbusCrc16.appendCrc(data);
      expect(frame.length, 8);
      expect(frame[6], 0xC5); // CRC low
      expect(frame[7], 0xCD); // CRC high
    });

    test('verify returns true for valid frame', () {
      final frame = Uint8List.fromList(
          [0x01, 0x03, 0x00, 0x00, 0x00, 0x0A, 0xC5, 0xCD]);
      expect(ModbusCrc16.verify(frame), isTrue);
    });

    test('verify returns false for corrupted frame', () {
      final frame = Uint8List.fromList(
          [0x01, 0x03, 0x00, 0x00, 0x00, 0x0B, 0xC5, 0xCD]);
      expect(ModbusCrc16.verify(frame), isFalse);
    });

    test('verify returns false for too-short frame', () {
      final frame = Uint8List.fromList([0x01, 0x03]);
      expect(ModbusCrc16.verify(frame), isFalse);
    });

    test('CRC16 for FC06 write single register', () {
      // 01 06 00 01 00 03 -> CRC should be 98 0B
      final data = Uint8List.fromList([0x01, 0x06, 0x00, 0x01, 0x00, 0x03]);
      final crc = ModbusCrc16.calculate(data);
      expect(crc & 0xFF, 0x98); // Low byte
      expect((crc >> 8) & 0xFF, 0x0B); // High byte
    });

    test('CRC16 for empty data', () {
      final data = Uint8List(0);
      final crc = ModbusCrc16.calculate(data);
      // CRC of empty data should be the initial value 0xFFFF
      expect(crc, 0xFFFF);
    });

    test('verify with exactly 3 bytes (minimum valid frame)', () {
      // 1 byte data + 2 bytes CRC
      final data = Uint8List.fromList([0x01]);
      final frame = ModbusCrc16.appendCrc(data);
      expect(frame.length, 3);
      expect(ModbusCrc16.verify(frame), isTrue);
    });

    test('round-trip: appendCrc then verify', () {
      final data =
          Uint8List.fromList([0x01, 0x10, 0x00, 0x01, 0x00, 0x02, 0x04,
            0x00, 0x0A, 0x01, 0x02]);
      final frame = ModbusCrc16.appendCrc(data);
      expect(ModbusCrc16.verify(frame), isTrue);
    });
  });
}
