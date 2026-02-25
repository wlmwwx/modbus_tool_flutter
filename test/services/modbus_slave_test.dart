import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_pdu.dart';
import 'package:modbus_tool/services/modbus_master.dart';
import 'package:modbus_tool/services/modbus_slave.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';
import 'package:modbus_tool/transport/tcp_transport.dart';

void main() {
  group('ModbusSlave', () {
    late ModbusSlave slave;

    setUp(() {
      slave = ModbusSlave(slaveId: 1);
      slave.setHoldingRegisters(0, [100, 200, 300, 400, 500]);
      slave.setCoils(0, [true, false, true, true, false, false, true, true]);
    });

    test('FC03 read holding registers', () {
      final request = ModbusPdu.readHoldingRegistersRequest(0, 3);
      final response = slave.processRequest(request);
      final decoded = ModbusPdu.decodeReadRegistersResponse(response);
      expect(decoded.values, [100, 200, 300]);
    });

    test('FC01 read coils', () {
      final request = ModbusPdu.readCoilsRequest(0, 8);
      final response = slave.processRequest(request);
      final decoded = ModbusPdu.decodeReadCoilsResponse(response, 8);
      expect(decoded.coils,
          [true, false, true, true, false, false, true, true]);
    });

    test('FC06 write single register', () {
      final request = ModbusPdu.writeSingleRegisterRequest(2, 999);
      final response = slave.processRequest(request);
      expect(slave.getHoldingRegister(2), 999);
      // Response should echo the request
      expect(response, equals(request));
    });

    test('FC05 write single coil', () {
      final request = ModbusPdu.writeSingleCoilRequest(5, true);
      slave.processRequest(request);
      expect(slave.getCoil(5), isTrue);
    });

    test('FC16 write multiple registers', () {
      final request =
          ModbusPdu.writeMultipleRegistersRequest(0, [111, 222, 333]);
      slave.processRequest(request);
      expect(slave.getHoldingRegisters(0, 3), [111, 222, 333]);
    });

    test('FC15 write multiple coils', () {
      final request =
          ModbusPdu.writeMultipleCoilsRequest(0, [false, true, false, true]);
      slave.processRequest(request);
      expect(slave.getCoil(0), isFalse);
      expect(slave.getCoil(1), isTrue);
      expect(slave.getCoil(2), isFalse);
      expect(slave.getCoil(3), isTrue);
    });

    test('returns exception for out-of-range address', () {
      final request = ModbusPdu.readHoldingRegistersRequest(999, 10);
      final response = slave.processRequest(request);
      // Should be exception response
      expect(response[0] & 0x80, 0x80); // Exception bit set
      expect(response[1], 0x02); // Illegal data address
    });

    test('returns exception for unsupported FC', () {
      final request =
          Uint8List.fromList([0x2B, 0x00, 0x00]); // FC43 not supported
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x01); // Illegal function
    });

    test('onHoldingRegistersWritten callback fires on FC06', () {
      int? callbackAddress;
      List<int>? callbackValues;
      slave.onHoldingRegistersWritten = (addr, vals) {
        callbackAddress = addr;
        callbackValues = vals;
      };

      final request = ModbusPdu.writeSingleRegisterRequest(3, 777);
      slave.processRequest(request);
      expect(callbackAddress, 3);
      expect(callbackValues, [777]);
    });

    test('onHoldingRegistersWritten callback fires on FC16', () {
      int? callbackAddress;
      List<int>? callbackValues;
      slave.onHoldingRegistersWritten = (addr, vals) {
        callbackAddress = addr;
        callbackValues = vals;
      };

      final request =
          ModbusPdu.writeMultipleRegistersRequest(5, [10, 20, 30]);
      slave.processRequest(request);
      expect(callbackAddress, 5);
      expect(callbackValues, [10, 20, 30]);
    });

    test('onCoilsWritten callback fires on FC05', () {
      int? callbackAddress;
      List<bool>? callbackValues;
      slave.onCoilsWritten = (addr, vals) {
        callbackAddress = addr;
        callbackValues = vals;
      };

      final request = ModbusPdu.writeSingleCoilRequest(7, true);
      slave.processRequest(request);
      expect(callbackAddress, 7);
      expect(callbackValues, [true]);
    });

    test('onCoilsWritten callback fires on FC15', () {
      int? callbackAddress;
      List<bool>? callbackValues;
      slave.onCoilsWritten = (addr, vals) {
        callbackAddress = addr;
        callbackValues = vals;
      };

      final request =
          ModbusPdu.writeMultipleCoilsRequest(2, [true, false, true]);
      slave.processRequest(request);
      expect(callbackAddress, 2);
      expect(callbackValues, [true, false, true]);
    });

    test('onRequestProcessed callback fires', () {
      Uint8List? cbRequest;
      Uint8List? cbResponse;
      slave.onRequestProcessed = (req, resp) {
        cbRequest = req;
        cbResponse = resp;
      };

      final request = ModbusPdu.readHoldingRegistersRequest(0, 1);
      final response = slave.processRequest(request);
      expect(cbRequest, equals(request));
      expect(cbResponse, equals(response));
    });

    test('FC04 read input registers', () {
      slave.setInputRegister(0, 50);
      slave.setInputRegister(1, 60);
      final request = ModbusPdu.readInputRegistersRequest(0, 2);
      final response = slave.processRequest(request);
      final decoded = ModbusPdu.decodeReadRegistersResponse(response);
      expect(decoded.values, [50, 60]);
    });

    test('FC02 read discrete inputs', () {
      slave.setDiscreteInput(0, true);
      slave.setDiscreteInput(1, false);
      slave.setDiscreteInput(2, true);
      final request = ModbusPdu.readDiscreteInputsRequest(0, 3);
      final response = slave.processRequest(request);
      final decoded = ModbusPdu.decodeReadCoilsResponse(response, 3);
      expect(decoded.coils, [true, false, true]);
    });

    test('FC05 write single coil off', () {
      slave.setCoil(3, true);
      expect(slave.getCoil(3), isTrue);
      final request = ModbusPdu.writeSingleCoilRequest(3, false);
      slave.processRequest(request);
      expect(slave.getCoil(3), isFalse);
    });

    test('FC01 out-of-range returns exception', () {
      final request = ModbusPdu.readCoilsRequest(998, 10);
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('FC02 out-of-range returns exception', () {
      final request = ModbusPdu.readDiscreteInputsRequest(998, 10);
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('FC04 out-of-range returns exception', () {
      final request = ModbusPdu.readInputRegistersRequest(998, 10);
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('FC05 out-of-range returns exception', () {
      final request = ModbusPdu.writeSingleCoilRequest(1000, true);
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('FC06 out-of-range returns exception', () {
      final request = ModbusPdu.writeSingleRegisterRequest(1000, 42);
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('FC15 out-of-range returns exception', () {
      final request = ModbusPdu.writeMultipleCoilsRequest(
          999, [true, true]); // 999+2=1001 > 1000
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('FC16 out-of-range returns exception', () {
      final request = ModbusPdu.writeMultipleRegistersRequest(
          999, [1, 2]); // 999+2=1001 > 1000
      final response = slave.processRequest(request);
      expect(response[0] & 0x80, 0x80);
      expect(response[1], 0x02);
    });

    test('public data accessors work correctly', () {
      slave.setHoldingRegister(10, 0xABCD);
      expect(slave.getHoldingRegister(10), 0xABCD);

      slave.setInputRegister(5, 12345);
      expect(slave.getInputRegister(5), 12345);

      slave.setDiscreteInput(3, true);
      expect(slave.getDiscreteInput(3), isTrue);

      slave.setCoil(7, true);
      expect(slave.getCoil(7), isTrue);
    });
  });

  group('SlaveServer integration', () {
    test('master reads from slave over TCP loopback', () async {
      // Set up slave
      final slave = ModbusSlave(slaveId: 1);
      slave.setHoldingRegisters(0, [111, 222, 333]);

      // Start server
      final serverTransport = TcpServerTransport();
      final server = SlaveServer(
        slaves: {1: slave},
        serverTransport: serverTransport,
      );
      await server.start(
          const TransportConfig(host: '127.0.0.1', port: 0));

      // Connect master
      final clientTransport = TcpTransport();
      await clientTransport.connect(TransportConfig(
        host: '127.0.0.1',
        port: serverTransport.port,
      ));
      final master = ModbusMaster(transport: clientTransport);

      // Read
      final values = await master.readHoldingRegisters(
          slaveId: 1, startAddress: 0, quantity: 3);
      expect(values, [111, 222, 333]);

      // Write and read back
      await master.writeSingleRegister(
          slaveId: 1, address: 0, value: 999);
      final updated = await master.readHoldingRegisters(
          slaveId: 1, startAddress: 0, quantity: 1);
      expect(updated, [999]);

      // Cleanup
      await clientTransport.disconnect();
      await server.stop();
    });

    test('master reads coils from slave over TCP loopback', () async {
      final slave = ModbusSlave(slaveId: 1);
      slave.setCoils(0, [true, false, true, true]);

      final serverTransport = TcpServerTransport();
      final server = SlaveServer(
        slaves: {1: slave},
        serverTransport: serverTransport,
      );
      await server.start(
          const TransportConfig(host: '127.0.0.1', port: 0));

      final clientTransport = TcpTransport();
      await clientTransport.connect(TransportConfig(
        host: '127.0.0.1',
        port: serverTransport.port,
      ));
      final master = ModbusMaster(transport: clientTransport);

      final coils = await master.readCoils(
          slaveId: 1, startAddress: 0, quantity: 4);
      expect(coils, [true, false, true, true]);

      // Write single coil and read back
      await master.writeSingleCoil(
          slaveId: 1, address: 1, value: true);
      final updatedCoils = await master.readCoils(
          slaveId: 1, startAddress: 0, quantity: 4);
      expect(updatedCoils, [true, true, true, true]);

      await clientTransport.disconnect();
      await server.stop();
    });

    test('master writes and reads multiple registers', () async {
      final slave = ModbusSlave(slaveId: 2);

      final serverTransport = TcpServerTransport();
      final server = SlaveServer(
        slaves: {2: slave},
        serverTransport: serverTransport,
      );
      await server.start(
          const TransportConfig(host: '127.0.0.1', port: 0));

      final clientTransport = TcpTransport();
      await clientTransport.connect(TransportConfig(
        host: '127.0.0.1',
        port: serverTransport.port,
      ));
      final master = ModbusMaster(transport: clientTransport);

      // Write multiple registers
      await master.writeMultipleRegisters(
          slaveId: 2, startAddress: 0, values: [1000, 2000, 3000]);

      // Read back
      final values = await master.readHoldingRegisters(
          slaveId: 2, startAddress: 0, quantity: 3);
      expect(values, [1000, 2000, 3000]);

      await clientTransport.disconnect();
      await server.stop();
    });

    test('server ignores request for unknown slave', () async {
      final slave = ModbusSlave(slaveId: 1);
      slave.setHoldingRegisters(0, [42]);

      final serverTransport = TcpServerTransport();
      final server = SlaveServer(
        slaves: {1: slave},
        serverTransport: serverTransport,
      );
      await server.start(
          const TransportConfig(host: '127.0.0.1', port: 0));

      final clientTransport = TcpTransport();
      await clientTransport.connect(TransportConfig(
        host: '127.0.0.1',
        port: serverTransport.port,
        timeout: const Duration(milliseconds: 500),
      ));
      final master = ModbusMaster(transport: clientTransport);

      // Request to slave 99 which doesn't exist - should timeout
      expect(
        () => master.readHoldingRegisters(
          slaveId: 99,
          startAddress: 0,
          quantity: 1,
          timeout: const Duration(milliseconds: 300),
        ),
        throwsA(anything),
      );

      await clientTransport.disconnect();
      await server.stop();
    });
  });
}
