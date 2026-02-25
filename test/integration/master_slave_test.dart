import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/models/log_entry.dart';
import 'package:modbus_tool/services/modbus_master.dart';
import 'package:modbus_tool/services/modbus_slave.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';
import 'package:modbus_tool/transport/tcp_transport.dart';

void main() {
  group('Master-Slave Integration', () {
    late ModbusSlave slave;
    late SlaveServer server;
    late TcpServerTransport serverTransport;
    late TcpTransport clientTransport;
    late ModbusMaster master;

    setUp(() async {
      // Set up slave with test data
      slave = ModbusSlave(
        slaveId: 1,
        holdingRegisterCount: 100,
        coilCount: 100,
        inputRegisterCount: 100,
        discreteInputCount: 100,
      );
      slave.setHoldingRegisters(0, [100, 200, 300, 400, 500]);
      slave.setCoils(0, [true, false, true, true, false, false, true, true]);
      slave.setInputRegister(0, 1000);
      slave.setInputRegister(1, 2000);
      slave.setDiscreteInput(0, true);
      slave.setDiscreteInput(1, false);
      slave.setDiscreteInput(2, true);

      // Start server on ephemeral port
      serverTransport = TcpServerTransport();
      server = SlaveServer(
        slaves: {1: slave},
        serverTransport: serverTransport,
      );
      await server.start(const TransportConfig(host: '127.0.0.1', port: 0));

      // Connect master
      clientTransport = TcpTransport();
      await clientTransport.connect(TransportConfig(
        host: '127.0.0.1',
        port: serverTransport.port,
      ));
      master = ModbusMaster(transport: clientTransport);
    });

    tearDown(() async {
      await clientTransport.disconnect();
      await server.stop();
    });

    test('FC03: read holding registers', () async {
      final values = await master.readHoldingRegisters(
        slaveId: 1,
        startAddress: 0,
        quantity: 5,
      );
      expect(values, [100, 200, 300, 400, 500]);
    });

    test('FC04: read input registers', () async {
      final values = await master.readInputRegisters(
        slaveId: 1,
        startAddress: 0,
        quantity: 2,
      );
      expect(values, [1000, 2000]);
    });

    test('FC01: read coils', () async {
      final coils = await master.readCoils(
        slaveId: 1,
        startAddress: 0,
        quantity: 8,
      );
      expect(coils, [true, false, true, true, false, false, true, true]);
    });

    test('FC02: read discrete inputs', () async {
      final dis = await master.readDiscreteInputs(
        slaveId: 1,
        startAddress: 0,
        quantity: 3,
      );
      expect(dis, [true, false, true]);
    });

    test('FC06: write single register and read back', () async {
      await master.writeSingleRegister(
        slaveId: 1,
        address: 0,
        value: 999,
      );
      final values = await master.readHoldingRegisters(
        slaveId: 1,
        startAddress: 0,
        quantity: 1,
      );
      expect(values, [999]);
    });

    test('FC05: write single coil and read back', () async {
      await master.writeSingleCoil(
        slaveId: 1,
        address: 4,
        value: true,
      );
      final coils = await master.readCoils(
        slaveId: 1,
        startAddress: 4,
        quantity: 1,
      );
      expect(coils, [true]);
    });

    test('FC16: write multiple registers and read back', () async {
      await master.writeMultipleRegisters(
        slaveId: 1,
        startAddress: 10,
        values: [111, 222, 333],
      );
      final values = await master.readHoldingRegisters(
        slaveId: 1,
        startAddress: 10,
        quantity: 3,
      );
      expect(values, [111, 222, 333]);
    });

    test('FC15: write multiple coils and read back', () async {
      await master.writeMultipleCoils(
        slaveId: 1,
        startAddress: 10,
        values: [true, false, true, false],
      );
      final coils = await master.readCoils(
        slaveId: 1,
        startAddress: 10,
        quantity: 4,
      );
      expect(coils, [true, false, true, false]);
    });

    test('multiple sequential operations', () async {
      // Write
      await master.writeSingleRegister(slaveId: 1, address: 0, value: 1);
      await master.writeSingleRegister(slaveId: 1, address: 1, value: 2);
      await master.writeSingleRegister(slaveId: 1, address: 2, value: 3);
      // Read all back
      final values = await master.readHoldingRegisters(
        slaveId: 1,
        startAddress: 0,
        quantity: 3,
      );
      expect(values, [1, 2, 3]);
    });

    test('logging callback fires for tx and rx', () async {
      final logs = <LogEntry>[];
      master.onLog = (entry) => logs.add(entry);
      await master.readHoldingRegisters(
        slaveId: 1,
        startAddress: 0,
        quantity: 1,
      );
      expect(logs.length, 2); // tx + rx
      expect(logs[0].direction, LogDirection.tx);
      expect(logs[1].direction, LogDirection.rx);
    });

    test('request to non-existent slave times out', () async {
      expect(
        () => master.readHoldingRegisters(
          slaveId: 99,
          startAddress: 0,
          quantity: 1,
          timeout: const Duration(milliseconds: 200),
        ),
        throwsA(isA<TimeoutException>()),
      );
    });
  });

  group('Multi-slave integration', () {
    test('two slaves on same server', () async {
      final slave1 = ModbusSlave(slaveId: 1);
      slave1.setHoldingRegisters(0, [111]);
      final slave2 = ModbusSlave(slaveId: 2);
      slave2.setHoldingRegisters(0, [222]);

      final serverTransport = TcpServerTransport();
      final server = SlaveServer(
        slaves: {1: slave1, 2: slave2},
        serverTransport: serverTransport,
      );
      await server.start(const TransportConfig(host: '127.0.0.1', port: 0));

      final clientTransport = TcpTransport();
      await clientTransport.connect(TransportConfig(
        host: '127.0.0.1',
        port: serverTransport.port,
      ));
      final master = ModbusMaster(transport: clientTransport);

      final v1 = await master.readHoldingRegisters(
        slaveId: 1,
        startAddress: 0,
        quantity: 1,
      );
      expect(v1, [111]);

      final v2 = await master.readHoldingRegisters(
        slaveId: 2,
        startAddress: 0,
        quantity: 1,
      );
      expect(v2, [222]);

      await clientTransport.disconnect();
      await server.stop();
    });
  });
}
