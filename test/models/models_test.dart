import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/models/connection_config.dart';
import 'package:modbus_tool/models/register_data.dart';
import 'package:modbus_tool/models/poll_definition.dart';
import 'package:modbus_tool/models/slave_config.dart';
import 'package:modbus_tool/models/log_entry.dart';

void main() {
  group('ConnectionConfig', () {
    test('default values are correct', () {
      const config = ConnectionConfig(type: ConnectionType.tcp);
      expect(config.host, '192.168.1.1');
      expect(config.port, 502);
      expect(config.timeoutMs, 1000);
      expect(config.autoReconnect, true);
      expect(config.bleDeviceId, isNull);
      expect(config.bleDeviceName, isNull);
      expect(config.bleServiceUuid, isNull);
      expect(config.bleCharUuid, isNull);
      expect(config.bleBaudRate, 9600);
    });

    test('JSON round-trip preserves all fields', () {
      const config = ConnectionConfig(
        type: ConnectionType.ble,
        host: '10.0.0.1',
        port: 1502,
        timeoutMs: 2000,
        autoReconnect: false,
        bleDeviceId: 'AA:BB:CC:DD:EE:FF',
        bleDeviceName: 'TestDevice',
        bleServiceUuid: '0000ffe0-0000-1000-8000-00805f9b34fb',
        bleCharUuid: '0000ffe1-0000-1000-8000-00805f9b34fb',
        bleBaudRate: 115200,
      );

      final json = config.toJson();
      final restored = ConnectionConfig.fromJson(json);

      expect(restored, config);
      expect(restored.type, ConnectionType.ble);
      expect(restored.host, '10.0.0.1');
      expect(restored.port, 1502);
      expect(restored.timeoutMs, 2000);
      expect(restored.autoReconnect, false);
      expect(restored.bleDeviceId, 'AA:BB:CC:DD:EE:FF');
      expect(restored.bleDeviceName, 'TestDevice');
      expect(restored.bleBaudRate, 115200);
    });

    test('JSON round-trip with defaults', () {
      const config = ConnectionConfig(type: ConnectionType.tcp);
      final json = config.toJson();
      final restored = ConnectionConfig.fromJson(json);
      expect(restored, config);
    });
  });

  group('RegisterValue', () {
    test('JSON round-trip preserves all fields', () {
      const reg = RegisterValue(
        address: 100,
        rawValue: 12345,
        alias: 'Temperature',
        format: DataFormat.signed16,
      );

      final json = reg.toJson();
      final restored = RegisterValue.fromJson(json);

      expect(restored, reg);
      expect(restored.address, 100);
      expect(restored.rawValue, 12345);
      expect(restored.alias, 'Temperature');
      expect(restored.format, DataFormat.signed16);
    });

    test('JSON round-trip with defaults', () {
      const reg = RegisterValue(address: 0, rawValue: 0);
      final json = reg.toJson();
      final restored = RegisterValue.fromJson(json);

      expect(restored, reg);
      expect(restored.alias, '');
      expect(restored.format, DataFormat.unsigned16);
    });
  });

  group('PollDefinition', () {
    test('JSON round-trip preserves all fields', () {
      const poll = PollDefinition(
        id: 'poll-1',
        slaveId: 2,
        functionCode: 4,
        startAddress: 100,
        quantity: 20,
        pollIntervalMs: 500,
        name: 'Input Registers',
        aliases: ['temp', 'humidity', 'pressure'],
      );

      final json = poll.toJson();
      final restored = PollDefinition.fromJson(json);

      expect(restored, poll);
      expect(restored.id, 'poll-1');
      expect(restored.slaveId, 2);
      expect(restored.functionCode, 4);
      expect(restored.startAddress, 100);
      expect(restored.quantity, 20);
      expect(restored.pollIntervalMs, 500);
      expect(restored.name, 'Input Registers');
      expect(restored.aliases, ['temp', 'humidity', 'pressure']);
    });

    test('JSON round-trip with defaults', () {
      const poll = PollDefinition(id: 'poll-default');
      final json = poll.toJson();
      final restored = PollDefinition.fromJson(json);

      expect(restored, poll);
      expect(restored.slaveId, 1);
      expect(restored.functionCode, 3);
      expect(restored.startAddress, 0);
      expect(restored.quantity, 10);
      expect(restored.pollIntervalMs, 1000);
      expect(restored.name, '');
      expect(restored.aliases, isEmpty);
    });
  });

  group('SlaveConfig', () {
    test('JSON round-trip preserves all fields', () {
      const slave = SlaveConfig(
        id: 'slave-1',
        slaveId: 5,
        coilCount: 100,
        discreteInputCount: 50,
        inputRegisterCount: 200,
        holdingRegisterCount: 300,
      );

      final json = slave.toJson();
      final restored = SlaveConfig.fromJson(json);

      expect(restored, slave);
      expect(restored.id, 'slave-1');
      expect(restored.slaveId, 5);
      expect(restored.coilCount, 100);
      expect(restored.discreteInputCount, 50);
      expect(restored.inputRegisterCount, 200);
      expect(restored.holdingRegisterCount, 300);
    });

    test('JSON round-trip with defaults', () {
      const slave = SlaveConfig(id: 'slave-default');
      final json = slave.toJson();
      final restored = SlaveConfig.fromJson(json);

      expect(restored, slave);
      expect(restored.slaveId, 1);
      expect(restored.coilCount, 10);
      expect(restored.discreteInputCount, 10);
      expect(restored.inputRegisterCount, 10);
      expect(restored.holdingRegisterCount, 10);
    });
  });

  group('LogEntry', () {
    test('creation with all fields', () {
      final now = DateTime.now();
      final entry = LogEntry(
        timestamp: now,
        direction: LogDirection.tx,
        data: [0x01, 0x03, 0x00, 0x00, 0x00, 0x0A],
        errorMessage: null,
      );

      expect(entry.timestamp, now);
      expect(entry.direction, LogDirection.tx);
      expect(entry.data, [0x01, 0x03, 0x00, 0x00, 0x00, 0x0A]);
      expect(entry.errorMessage, isNull);
    });

    test('creation with error message', () {
      final entry = LogEntry(
        timestamp: DateTime(2024, 1, 1),
        direction: LogDirection.error,
        data: [],
        errorMessage: 'Connection timeout',
      );

      expect(entry.direction, LogDirection.error);
      expect(entry.errorMessage, 'Connection timeout');
      expect(entry.data, isEmpty);
    });

    test('equality comparison', () {
      final time = DateTime(2024, 6, 15, 10, 30);
      final entry1 = LogEntry(
        timestamp: time,
        direction: LogDirection.rx,
        data: [0x01, 0x02],
      );
      final entry2 = LogEntry(
        timestamp: time,
        direction: LogDirection.rx,
        data: [0x01, 0x02],
      );
      expect(entry1, entry2);
    });
  });
}
