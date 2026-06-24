import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_pdu.dart';

void main() {
  // =========================================================================
  // Request encoding (Master -> Slave)
  // =========================================================================
  group('Request encoding', () {
    test('FC01 read coils request', () {
      final pdu = ModbusPdu.readCoilsRequest(19, 37);
      // FC=01, start=0x0013, qty=0x0025
      expect(pdu, orderedEquals([0x01, 0x00, 0x13, 0x00, 0x25]));
    });

    test('FC02 read discrete inputs request', () {
      final pdu = ModbusPdu.readDiscreteInputsRequest(196, 22);
      // FC=02, start=0x00C4, qty=0x0016
      expect(pdu, orderedEquals([0x02, 0x00, 0xC4, 0x00, 0x16]));
    });

    test('FC03 read holding registers request', () {
      final pdu = ModbusPdu.readHoldingRegistersRequest(107, 3);
      // FC=03, start=0x006B, qty=0x0003
      expect(pdu, orderedEquals([0x03, 0x00, 0x6B, 0x00, 0x03]));
    });

    test('FC04 read input registers request', () {
      final pdu = ModbusPdu.readInputRegistersRequest(8, 1);
      // FC=04, start=0x0008, qty=0x0001
      expect(pdu, orderedEquals([0x04, 0x00, 0x08, 0x00, 0x01]));
    });

    test('FC05 write single coil ON', () {
      final pdu = ModbusPdu.writeSingleCoilRequest(172, true);
      // FC=05, addr=0x00AC, value=0xFF00
      expect(pdu, orderedEquals([0x05, 0x00, 0xAC, 0xFF, 0x00]));
    });

    test('FC05 write single coil OFF', () {
      final pdu = ModbusPdu.writeSingleCoilRequest(172, false);
      // FC=05, addr=0x00AC, value=0x0000
      expect(pdu, orderedEquals([0x05, 0x00, 0xAC, 0x00, 0x00]));
    });

    test('FC06 write single register', () {
      final pdu = ModbusPdu.writeSingleRegisterRequest(1, 3);
      // FC=06, addr=0x0001, value=0x0003
      expect(pdu, orderedEquals([0x06, 0x00, 0x01, 0x00, 0x03]));
    });

    test('FC15 write multiple coils', () {
      // Write 10 coils starting at address 19:
      // coils: [true, false, true, true, false, false, true, true, true, false]
      final coils = [true, false, true, true, false, false, true, true, true, false];
      final pdu = ModbusPdu.writeMultipleCoilsRequest(19, coils);
      // FC=0x0F, start=0x0013, qty=0x000A, byteCount=2
      // Byte 0: bits 0-7 = 1,0,1,1,0,0,1,1 = 0xCD
      // Byte 1: bits 8-9 = 1,0 = 0x01
      expect(pdu,
          orderedEquals([0x0F, 0x00, 0x13, 0x00, 0x0A, 0x02, 0xCD, 0x01]));
    });

    test('FC16 write multiple registers', () {
      final pdu = ModbusPdu.writeMultipleRegistersRequest(1, [0x000A, 0x0102]);
      // FC=0x10, start=0x0001, qty=0x0002, byteCount=4, data=00 0A 01 02
      expect(pdu, orderedEquals(
          [0x10, 0x00, 0x01, 0x00, 0x02, 0x04, 0x00, 0x0A, 0x01, 0x02]));
    });
  });

  // =========================================================================
  // Response decoding (Master receives)
  // =========================================================================
  group('Response decoding', () {
    test('FC03 response with multiple registers', () {
      // FC=03, byteCount=6, values: 0x022B, 0x0000, 0x0064
      final pdu = Uint8List.fromList(
          [0x03, 0x06, 0x02, 0x2B, 0x00, 0x00, 0x00, 0x64]);
      final resp = ModbusPdu.decodeReadRegistersResponse(pdu);
      expect(resp.functionCode, 0x03);
      expect(resp.isException, isFalse);
      expect(resp.values, orderedEquals([0x022B, 0x0000, 0x0064]));
    });

    test('FC04 response with input registers', () {
      // FC=04, byteCount=2, value: 0x000A
      final pdu = Uint8List.fromList([0x04, 0x02, 0x00, 0x0A]);
      final resp = ModbusPdu.decodeReadRegistersResponse(pdu);
      expect(resp.functionCode, 0x04);
      expect(resp.values, orderedEquals([0x000A]));
    });

    test('FC01 response with coils (bit extraction)', () {
      // FC=01, byteCount=1, data=0xCD => bits: 1,0,1,1,0,0,1,1
      // Request was for 5 coils
      final pdu = Uint8List.fromList([0x01, 0x01, 0xCD]);
      final resp = ModbusPdu.decodeReadCoilsResponse(pdu, 5);
      expect(resp.functionCode, 0x01);
      expect(resp.coils!.length, 5);
      expect(resp.coils, orderedEquals([true, false, true, true, false]));
    });

    test('FC02 response with discrete inputs', () {
      // FC=02, byteCount=1, data=0x05 => bits: 1,0,1,0,0,0,0,0
      final pdu = Uint8List.fromList([0x02, 0x01, 0x05]);
      final resp = ModbusPdu.decodeReadCoilsResponse(pdu, 3);
      expect(resp.functionCode, 0x02);
      expect(resp.coils!.length, 3);
      expect(resp.coils, orderedEquals([true, false, true]));
    });

    test('Exception response detection', () {
      // FC=0x83 (FC03 + 0x80), exception code 0x02 (Illegal Data Address)
      final pdu = Uint8List.fromList([0x83, 0x02]);
      final resp = ModbusPdu.decodeResponse(pdu);
      expect(resp.isException, isTrue);
      expect(resp.functionCode, 0x03);
      expect(resp.exceptionCode, 0x02);
    });

    test('FC06 write echo response', () {
      // FC=06, addr=0x0001, value=0x0003
      final pdu = Uint8List.fromList([0x06, 0x00, 0x01, 0x00, 0x03]);
      final resp = ModbusPdu.decodeWriteResponse(pdu);
      expect(resp.functionCode, 0x06);
      expect(resp.address, 0x0001);
      expect(resp.quantity, 0x0003);
    });

    test('FC05 write single coil echo response', () {
      final pdu = Uint8List.fromList([0x05, 0x00, 0xAC, 0xFF, 0x00]);
      final resp = ModbusPdu.decodeWriteResponse(pdu);
      expect(resp.functionCode, 0x05);
      expect(resp.address, 0x00AC);
      expect(resp.quantity, 0xFF00);
    });

    test('FC15 write multiple coils response', () {
      final pdu = Uint8List.fromList([0x0F, 0x00, 0x13, 0x00, 0x0A]);
      final resp = ModbusPdu.decodeWriteResponse(pdu);
      expect(resp.functionCode, 0x0F);
      expect(resp.address, 0x0013);
      expect(resp.quantity, 0x000A);
    });

    test('FC16 write multiple registers response', () {
      final pdu = Uint8List.fromList([0x10, 0x00, 0x01, 0x00, 0x02]);
      final resp = ModbusPdu.decodeWriteResponse(pdu);
      expect(resp.functionCode, 0x10);
      expect(resp.address, 0x0001);
      expect(resp.quantity, 0x0002);
    });

    test('generic decodeResponse dispatches FC03 correctly', () {
      final pdu = Uint8List.fromList(
          [0x03, 0x04, 0x00, 0x01, 0x00, 0x02]);
      final resp = ModbusPdu.decodeResponse(pdu);
      expect(resp.functionCode, 0x03);
      expect(resp.values, orderedEquals([0x0001, 0x0002]));
    });

    test('generic decodeResponse dispatches FC06 correctly', () {
      final pdu = Uint8List.fromList([0x06, 0x00, 0x01, 0x00, 0x03]);
      final resp = ModbusPdu.decodeResponse(pdu);
      expect(resp.functionCode, 0x06);
      expect(resp.address, 0x0001);
      expect(resp.quantity, 0x0003);
    });
  });

  // =========================================================================
  // Response encoding (Slave sends)
  // =========================================================================
  group('Response encoding', () {
    test('FC03 read holding registers response', () {
      final pdu = ModbusPdu.readHoldingRegistersResponse([0x022B, 0x0000, 0x0064]);
      expect(pdu, orderedEquals(
          [0x03, 0x06, 0x02, 0x2B, 0x00, 0x00, 0x00, 0x64]));
    });

    test('FC04 read input registers response', () {
      final pdu = ModbusPdu.readInputRegistersResponse([0x000A]);
      expect(pdu, orderedEquals([0x04, 0x02, 0x00, 0x0A]));
    });

    test('FC01 read coils response', () {
      final coils = [true, false, true, true, false, false, true, true, true, false];
      final pdu = ModbusPdu.readCoilsResponse(coils);
      // FC=01, byteCount=2, data: 0xCD, 0x01
      expect(pdu, orderedEquals([0x01, 0x02, 0xCD, 0x01]));
    });

    test('FC02 read discrete inputs response', () {
      final coils = [true, false, true];
      final pdu = ModbusPdu.readDiscreteInputsResponse(coils);
      // FC=02, byteCount=1, data: 0x05 (bits: 1,0,1)
      expect(pdu, orderedEquals([0x02, 0x01, 0x05]));
    });

    test('FC05 write single coil response (echo)', () {
      final pdu = ModbusPdu.writeSingleCoilResponse(172, true);
      expect(pdu, orderedEquals([0x05, 0x00, 0xAC, 0xFF, 0x00]));
    });

    test('FC06 write single register response (echo)', () {
      final pdu = ModbusPdu.writeSingleRegisterResponse(1, 3);
      expect(pdu, orderedEquals([0x06, 0x00, 0x01, 0x00, 0x03]));
    });

    test('FC15 write multiple coils response', () {
      final pdu = ModbusPdu.writeMultipleCoilsResponse(19, 10);
      expect(pdu, orderedEquals([0x0F, 0x00, 0x13, 0x00, 0x0A]));
    });

    test('FC16 write multiple registers response', () {
      final pdu = ModbusPdu.writeMultipleRegistersResponse(1, 2);
      expect(pdu, orderedEquals([0x10, 0x00, 0x01, 0x00, 0x02]));
    });

    test('Exception response encoding', () {
      final pdu = ModbusPdu.exceptionResponse(0x03, 0x02);
      expect(pdu, orderedEquals([0x83, 0x02]));
    });

    test('Exception response for FC01', () {
      final pdu = ModbusPdu.exceptionResponse(0x01, 0x01);
      expect(pdu, orderedEquals([0x81, 0x01]));
    });
  });

  // =========================================================================
  // Request decoding (Slave receives)
  // =========================================================================
  group('Request decoding', () {
    test('FC03 read holding registers request decoding', () {
      final pdu = Uint8List.fromList([0x03, 0x00, 0x6B, 0x00, 0x03]);
      final req = ModbusPdu.decodeReadRequest(pdu);
      expect(req.functionCode, 0x03);
      expect(req.startAddress, 107);
      expect(req.quantity, 3);
    });

    test('FC01 read coils request decoding', () {
      final pdu = Uint8List.fromList([0x01, 0x00, 0x13, 0x00, 0x25]);
      final req = ModbusPdu.decodeReadRequest(pdu);
      expect(req.functionCode, 0x01);
      expect(req.startAddress, 19);
      expect(req.quantity, 37);
    });

    test('FC02 read discrete inputs request decoding', () {
      final pdu = Uint8List.fromList([0x02, 0x00, 0xC4, 0x00, 0x16]);
      final req = ModbusPdu.decodeReadRequest(pdu);
      expect(req.functionCode, 0x02);
      expect(req.startAddress, 196);
      expect(req.quantity, 22);
    });

    test('FC04 read input registers request decoding', () {
      final pdu = Uint8List.fromList([0x04, 0x00, 0x08, 0x00, 0x01]);
      final req = ModbusPdu.decodeReadRequest(pdu);
      expect(req.functionCode, 0x04);
      expect(req.startAddress, 8);
      expect(req.quantity, 1);
    });

    test('FC05 write single coil request decoding (ON)', () {
      final pdu = Uint8List.fromList([0x05, 0x00, 0xAC, 0xFF, 0x00]);
      final req = ModbusPdu.decodeWriteSingleCoilRequest(pdu);
      expect(req.address, 0x00AC);
      expect(req.value, isTrue);
    });

    test('FC05 write single coil request decoding (OFF)', () {
      final pdu = Uint8List.fromList([0x05, 0x00, 0xAC, 0x00, 0x00]);
      final req = ModbusPdu.decodeWriteSingleCoilRequest(pdu);
      expect(req.address, 0x00AC);
      expect(req.value, isFalse);
    });

    test('FC06 write single register request decoding', () {
      final pdu = Uint8List.fromList([0x06, 0x00, 0x01, 0x00, 0x03]);
      final req = ModbusPdu.decodeWriteSingleRegisterRequest(pdu);
      expect(req.address, 1);
      expect(req.value, 3);
    });

    test('FC15 write multiple coils request decoding', () {
      final pdu = Uint8List.fromList(
          [0x0F, 0x00, 0x13, 0x00, 0x0A, 0x02, 0xCD, 0x01]);
      final req = ModbusPdu.decodeWriteMultipleCoilsRequest(pdu);
      expect(req.startAddress, 19);
      expect(req.values.length, 10);
      expect(req.values,
          orderedEquals([true, false, true, true, false, false, true, true, true, false]));
    });

    test('FC16 write multiple registers request decoding', () {
      final pdu = Uint8List.fromList(
          [0x10, 0x00, 0x01, 0x00, 0x02, 0x04, 0x00, 0x0A, 0x01, 0x02]);
      final req = ModbusPdu.decodeWriteMultipleRegistersRequest(pdu);
      expect(req.startAddress, 1);
      expect(req.values.length, 2);
      expect(req.values, orderedEquals([0x000A, 0x0102]));
    });

    test('decodeReadRequest throws on too-short PDU', () {
      final pdu = Uint8List.fromList([0x03, 0x00]);
      expect(() => ModbusPdu.decodeReadRequest(pdu), throwsArgumentError);
    });
  });

  // =========================================================================
  // Round-trip tests
  // =========================================================================
  group('Round-trip', () {
    test('FC03 encode request -> decode request -> encode response -> decode response', () {
      // Master encodes request
      final requestPdu = ModbusPdu.readHoldingRegistersRequest(100, 3);
      // Slave decodes request
      final req = ModbusPdu.decodeReadRequest(requestPdu);
      expect(req.functionCode, 0x03);
      expect(req.startAddress, 100);
      expect(req.quantity, 3);

      // Slave encodes response
      final responsePdu =
          ModbusPdu.readHoldingRegistersResponse([0x1234, 0x5678, 0x9ABC]);
      // Master decodes response
      final resp = ModbusPdu.decodeReadRegistersResponse(responsePdu);
      expect(resp.values, orderedEquals([0x1234, 0x5678, 0x9ABC]));
    });

    test('FC16 encode request -> decode request round-trip', () {
      final values = [0x1111, 0x2222, 0x3333];
      final requestPdu = ModbusPdu.writeMultipleRegistersRequest(10, values);
      final req = ModbusPdu.decodeWriteMultipleRegistersRequest(requestPdu);
      expect(req.startAddress, 10);
      expect(req.values, orderedEquals(values));
    });

    test('FC15 encode request -> decode request round-trip', () {
      final coils = [true, true, false, true, false, true, false, false, true];
      final requestPdu = ModbusPdu.writeMultipleCoilsRequest(5, coils);
      final req = ModbusPdu.decodeWriteMultipleCoilsRequest(requestPdu);
      expect(req.startAddress, 5);
      expect(req.values, orderedEquals(coils));
    });
  });
}
