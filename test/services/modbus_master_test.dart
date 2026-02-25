import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:modbus_tool/models/log_entry.dart';
import 'package:modbus_tool/protocol/modbus_exception.dart';
import 'package:modbus_tool/protocol/modbus_pdu.dart';
import 'package:modbus_tool/protocol/modbus_tcp_adu.dart';
import 'package:modbus_tool/protocol/modbus_rtu_adu.dart';
import 'package:modbus_tool/services/modbus_master.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';

@GenerateMocks([ModbusTransport])
import 'modbus_master_test.mocks.dart';

void main() {
  late MockModbusTransport mockTransport;
  late ModbusMaster master;

  setUp(() {
    mockTransport = MockModbusTransport();
    master = ModbusMaster(transport: mockTransport, aduType: AduType.tcp);
  });

  group('readHoldingRegisters (FC03)', () {
    test('returns register values on valid response', () async {
      const slaveId = 1;
      const startAddress = 0;
      const quantity = 2;

      // Build expected response: FC03 response with values [100, 200]
      final responsePdu =
          ModbusPdu.readHoldingRegistersResponse([100, 200]);
      final responseFrame = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: slaveId,
        pdu: responsePdu,
      );

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => responseFrame);

      final result = await master.readHoldingRegisters(
        slaveId: slaveId,
        startAddress: startAddress,
        quantity: quantity,
      );

      expect(result, equals([100, 200]));
      verify(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .called(1);
    });
  });

  group('readCoils (FC01)', () {
    test('returns correct bool list for coils response', () async {
      const slaveId = 1;
      const startAddress = 0;
      const quantity = 8;

      // 0xA5 = 10100101 in binary
      // Bit unpacking (LSB first): bit0=1, bit1=0, bit2=1, bit3=0,
      //   bit4=0, bit5=1, bit6=0, bit7=1
      // So coils = [true, false, true, false, false, true, false, true]
      final responsePdu = Uint8List.fromList([0x01, 0x01, 0xA5]);
      final responseFrame = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: slaveId,
        pdu: responsePdu,
      );

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => responseFrame);

      final result = await master.readCoils(
        slaveId: slaveId,
        startAddress: startAddress,
        quantity: quantity,
      );

      expect(result, equals([
        true, false, true, false, false, true, false, true,
      ]));
    });
  });

  group('writeSingleRegister (FC06)', () {
    test('completes without exception on valid echo response', () async {
      const slaveId = 1;
      const address = 10;
      const value = 0x1234;

      // FC06 echo response: same as request
      final responsePdu =
          ModbusPdu.writeSingleRegisterResponse(address, value);
      final responseFrame = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: slaveId,
        pdu: responsePdu,
      );

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => responseFrame);

      // Should not throw
      await master.writeSingleRegister(
        slaveId: slaveId,
        address: address,
        value: value,
      );

      verify(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .called(1);
    });
  });

  group('exception response', () {
    test('throws ModbusException on error response for FC03', () async {
      const slaveId = 1;

      // Exception response: FC83 (0x80 | 0x03) + exception code 0x02
      final responsePdu = ModbusPdu.exceptionResponse(0x03, 0x02);
      final responseFrame = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: slaveId,
        pdu: responsePdu,
      );

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => responseFrame);

      expect(
        () => master.readHoldingRegisters(
          slaveId: slaveId,
          startAddress: 0,
          quantity: 2,
        ),
        throwsA(isA<ModbusException>().having(
          (e) => e.exceptionCode,
          'exceptionCode',
          0x02,
        )),
      );
    });
  });

  group('RTU mode', () {
    test('correctly encodes and decodes RTU frames', () async {
      final rtuMaster = ModbusMaster(
        transport: mockTransport,
        aduType: AduType.rtu,
      );

      const slaveId = 1;

      // Build an RTU-framed response for FC03 with values [500]
      final responsePdu = ModbusPdu.readHoldingRegistersResponse([500]);
      final responseFrame = ModbusRtuAdu.encode(
        slaveAddress: slaveId,
        pdu: responsePdu,
      );

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => responseFrame);

      final result = await rtuMaster.readHoldingRegisters(
        slaveId: slaveId,
        startAddress: 0,
        quantity: 1,
      );

      expect(result, equals([500]));
    });
  });

  group('onLog callback', () {
    test('logs tx on send and rx on successful receive', () async {
      const slaveId = 1;
      final logEntries = <LogEntry>[];

      master.onLog = (entry) => logEntries.add(entry);

      final responsePdu = ModbusPdu.readHoldingRegistersResponse([42]);
      final responseFrame = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: slaveId,
        pdu: responsePdu,
      );

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => responseFrame);

      await master.readHoldingRegisters(
        slaveId: slaveId,
        startAddress: 0,
        quantity: 1,
      );

      expect(logEntries.length, 2);
      expect(logEntries[0].direction, LogDirection.tx);
      expect(logEntries[1].direction, LogDirection.rx);
    });

    test('logs error entry on transport failure', () async {
      const slaveId = 1;
      final logEntries = <LogEntry>[];

      master.onLog = (entry) => logEntries.add(entry);

      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenThrow(TimeoutException('Request timed out'));

      expect(
        () => master.readHoldingRegisters(
          slaveId: slaveId,
          startAddress: 0,
          quantity: 1,
        ),
        throwsA(isA<TimeoutException>()),
      );

      // Wait for the async to complete
      await Future.delayed(Duration.zero);

      // Should have tx log entry and error log entry
      expect(logEntries.length, 2);
      expect(logEntries[0].direction, LogDirection.tx);
      expect(logEntries[1].direction, LogDirection.error);
      expect(logEntries[1].errorMessage, isNotNull);
    });
  });
}
