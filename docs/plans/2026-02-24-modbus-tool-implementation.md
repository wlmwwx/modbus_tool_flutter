# Modbus Tool App - Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a Flutter app (iOS + Android) that provides professional Modbus Poll (Master) and Slave (Server) functionality with TCP, UDP, RTU over TCP/UDP, and BLE transport support.

**Architecture:** 4-layer architecture (UI → State → Service → Protocol+Transport) with a unified custom Modbus protocol layer. Master and Slave share the same PDU codec. Transport layer is pluggable via an abstract interface. State managed with Riverpod.

**Tech Stack:** Flutter 3.41.2, Dart 3.11, Riverpod, flutter_blue_plus, fl_chart, freezed, json_serializable

---

## Phase 1: Foundation

### Task 1: Project Scaffolding

**Files:**
- Create: Flutter project at `/Volumes/data/Project/flutter/modbus_tool/`
- Create: folder structure under `lib/`

**Step 1: Create Flutter project**

```bash
cd /Volumes/data/Project/flutter/modbus_tool
# Project is in existing dir, so create in temp and move
flutter create --org com.modbustool --project-name modbus_tool --platforms ios,android /tmp/modbus_tool_init
cp -r /tmp/modbus_tool_init/* /Volumes/data/Project/flutter/modbus_tool/
cp -r /tmp/modbus_tool_init/.* /Volumes/data/Project/flutter/modbus_tool/ 2>/dev/null || true
rm -rf /tmp/modbus_tool_init
```

**Step 2: Create folder structure**

```
lib/
├── main.dart
├── app.dart
├── l10n/                          # Internationalization
├── models/                        # Data models (freezed)
│   ├── connection_config.dart
│   ├── register_data.dart
│   ├── poll_definition.dart
│   ├── slave_config.dart
│   └── log_entry.dart
├── protocol/                      # Modbus protocol layer
│   ├── modbus_pdu.dart            # PDU codec (shared)
│   ├── modbus_tcp_adu.dart        # TCP ADU (MBAP header)
│   ├── modbus_rtu_adu.dart        # RTU ADU (addr + CRC16)
│   ├── modbus_crc16.dart          # CRC16 calculation
│   └── modbus_exception.dart      # Modbus exception codes
├── transport/                     # Transport layer
│   ├── modbus_transport.dart      # Abstract interface
│   ├── tcp_transport.dart
│   ├── udp_transport.dart
│   ├── rtu_over_tcp_transport.dart
│   └── ble_transport.dart
├── services/                      # Business logic
│   ├── modbus_master.dart         # Poll/read/write logic
│   └── modbus_slave.dart          # Listen/respond logic
├── providers/                     # Riverpod providers
│   ├── connection_provider.dart
│   ├── poll_provider.dart
│   ├── slave_provider.dart
│   ├── log_provider.dart
│   └── settings_provider.dart
├── pages/                         # UI pages
│   ├── poll_page.dart
│   ├── slave_page.dart
│   ├── log_page.dart
│   └── settings_page.dart
└── widgets/                       # Reusable widgets
    ├── register_table.dart
    ├── connection_status_bar.dart
    ├── write_dialog.dart
    ├── format_selector.dart
    └── realtime_chart.dart
```

```bash
mkdir -p lib/{models,protocol,transport,services,providers,pages,widgets,l10n}
mkdir -p test/{protocol,transport,services,models}
```

**Step 3: Add dependencies to pubspec.yaml**

Add to `dependencies`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  flutter_blue_plus: ^1.35.2
  fl_chart: ^0.70.2
  shared_preferences: ^2.3.4
  path_provider: ^2.1.5
  share_plus: ^10.1.4
  intl: ^0.19.0
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0
  collection: ^1.19.0
```

Add to `dev_dependencies`:
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  build_runner: ^2.4.14
  freezed: ^2.5.7
  json_serializable: ^6.9.4
  riverpod_generator: ^2.6.3
  mockito: ^5.4.5
  build_verify: ^3.1.0
```

**Step 4: Run flutter pub get**

```bash
cd /Volumes/data/Project/flutter/modbus_tool && flutter pub get
```

**Step 5: Commit**

```bash
git add -A && git commit -m "chore: scaffold Flutter project with folder structure and dependencies"
```

---

### Task 2: Data Models

**Files:**
- Create: `lib/models/connection_config.dart`
- Create: `lib/models/register_data.dart`
- Create: `lib/models/poll_definition.dart`
- Create: `lib/models/slave_config.dart`
- Create: `lib/models/log_entry.dart`
- Test: `test/models/models_test.dart`

**Step 1: Define enums and base types**

```dart
// lib/models/connection_config.dart
enum ConnectionType { tcp, udp, rtuOverTcp, rtuOverUdp, ble }
enum ModbusMode { master, slave }

// Connection parameters - use freezed
@freezed
class ConnectionConfig with _$ConnectionConfig {
  const factory ConnectionConfig({
    required ConnectionType type,
    @Default('192.168.1.1') String host,
    @Default(502) int port,
    @Default(1000) int timeoutMs,
    @Default(true) bool autoReconnect,
    // BLE specific
    String? bleDeviceId,
    String? bleServiceUuid,
    String? bleCharUuid,
    @Default(9600) int bleBaudRate,
  }) = _ConnectionConfig;

  factory ConnectionConfig.fromJson(Map<String, dynamic> json) =>
      _$ConnectionConfigFromJson(json);
}
```

```dart
// lib/models/register_data.dart
enum DataFormat { signed16, unsigned16, signed32be, signed32le, unsigned32be, unsigned32le, float32be, float32le, hex, binary, ascii }
enum DataArea { coils, discreteInputs, inputRegisters, holdingRegisters }

@freezed
class RegisterValue with _$RegisterValue {
  const factory RegisterValue({
    required int address,
    required int rawValue,       // Raw 16-bit register value
    @Default('') String alias,
    @Default(DataFormat.unsigned16) DataFormat format,
  }) = _RegisterValue;

  factory RegisterValue.fromJson(Map<String, dynamic> json) =>
      _$RegisterValueFromJson(json);
}
```

```dart
// lib/models/poll_definition.dart
@freezed
class PollDefinition with _$PollDefinition {
  const factory PollDefinition({
    required String id,            // UUID
    @Default(1) int slaveId,
    @Default(3) int functionCode,  // FC03 default
    @Default(0) int startAddress,
    @Default(10) int quantity,
    @Default(1000) int pollIntervalMs,
    @Default('') String name,
    @Default([]) List<String> aliases, // per-register aliases
  }) = _PollDefinition;

  factory PollDefinition.fromJson(Map<String, dynamic> json) =>
      _$PollDefinitionFromJson(json);
}
```

```dart
// lib/models/slave_config.dart
@freezed
class SlaveConfig with _$SlaveConfig {
  const factory SlaveConfig({
    required String id,
    @Default(1) int slaveId,
    @Default(10) int coilCount,
    @Default(10) int discreteInputCount,
    @Default(10) int inputRegisterCount,
    @Default(10) int holdingRegisterCount,
  }) = _SlaveConfig;

  factory SlaveConfig.fromJson(Map<String, dynamic> json) =>
      _$SlaveConfigFromJson(json);
}
```

```dart
// lib/models/log_entry.dart
enum LogDirection { tx, rx, error }

@freezed
class LogEntry with _$LogEntry {
  const factory LogEntry({
    required DateTime timestamp,
    required LogDirection direction,
    required List<int> data,
    String? errorMessage,
  }) = _LogEntry;
}
```

**Step 2: Run build_runner to generate freezed code**

```bash
cd /Volumes/data/Project/flutter/modbus_tool && dart run build_runner build --delete-conflicting-outputs
```

**Step 3: Write model tests**

```dart
// test/models/models_test.dart
void main() {
  group('ConnectionConfig', () {
    test('default values', () {
      const config = ConnectionConfig(type: ConnectionType.tcp);
      expect(config.host, '192.168.1.1');
      expect(config.port, 502);
      expect(config.timeoutMs, 1000);
    });

    test('JSON round-trip', () {
      const config = ConnectionConfig(type: ConnectionType.tcp, host: '10.0.0.1', port: 503);
      final json = config.toJson();
      final restored = ConnectionConfig.fromJson(json);
      expect(restored, config);
    });
  });

  group('PollDefinition', () {
    test('default FC is 03', () {
      final def = PollDefinition(id: 'test');
      expect(def.functionCode, 3);
      expect(def.quantity, 10);
    });
  });
}
```

**Step 4: Run tests**

```bash
flutter test test/models/
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: add data models with freezed serialization"
```

---

### Task 3: CRC16 and PDU Codec

**Files:**
- Create: `lib/protocol/modbus_crc16.dart`
- Create: `lib/protocol/modbus_exception.dart`
- Create: `lib/protocol/modbus_pdu.dart`
- Test: `test/protocol/modbus_crc16_test.dart`
- Test: `test/protocol/modbus_pdu_test.dart`

**Step 1: Write CRC16 failing tests**

```dart
// test/protocol/modbus_crc16_test.dart
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_crc16.dart';

void main() {
  group('ModbusCrc16', () {
    test('known CRC16 for FC03 request', () {
      // Slave 1, FC03, addr 0, qty 10: 01 03 00 00 00 0A C5 CD
      final data = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0A]);
      final crc = ModbusCrc16.calculate(data);
      expect(crc, 0xCDC5); // Low byte first in frame, but value is 0xCDC5
    });

    test('CRC16 for single byte', () {
      final data = Uint8List.fromList([0x01]);
      final crc = ModbusCrc16.calculate(data);
      expect(crc, isNot(0)); // Non-zero for non-empty input
    });

    test('verify CRC appended frame', () {
      // Full frame with CRC should verify to true
      final frame = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0A, 0xC5, 0xCD]);
      expect(ModbusCrc16.verify(frame), isTrue);
    });

    test('corrupted frame fails verify', () {
      final frame = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0B, 0xC5, 0xCD]);
      expect(ModbusCrc16.verify(frame), isFalse);
    });
  });
}
```

**Step 2: Run tests to verify failure**

```bash
flutter test test/protocol/modbus_crc16_test.dart
```
Expected: FAIL (file doesn't exist)

**Step 3: Implement CRC16**

```dart
// lib/protocol/modbus_crc16.dart
import 'dart:typed_data';

class ModbusCrc16 {
  static const _table = <int>[/* precomputed CRC16 table - 256 entries */];

  /// Calculate CRC16 for Modbus RTU
  static int calculate(Uint8List data) {
    int crc = 0xFFFF;
    for (final byte in data) {
      crc = ((crc >> 8) & 0xFF) ^ _table[(crc ^ byte) & 0xFF];
    }
    return crc;
  }

  /// Append CRC16 to data, returns new buffer with 2 CRC bytes (low byte first)
  static Uint8List appendCrc(Uint8List data) {
    final crc = calculate(data);
    final result = Uint8List(data.length + 2);
    result.setAll(0, data);
    result[data.length] = crc & 0xFF;       // Low byte
    result[data.length + 1] = (crc >> 8) & 0xFF; // High byte
    return result;
  }

  /// Verify CRC16 of a complete RTU frame (last 2 bytes are CRC)
  static bool verify(Uint8List frame) {
    if (frame.length < 3) return false;
    final data = Uint8List.sublistView(frame, 0, frame.length - 2);
    final expected = frame[frame.length - 2] | (frame[frame.length - 1] << 8);
    return calculate(data) == expected;
  }

  // Generate table at compile time using standard polynomial 0xA001
  static List<int> _generateTable() { /* ... */ }
}
```

Note: The full CRC16 lookup table (256 entries) must be generated from the standard Modbus polynomial 0xA001. Use the standard algorithm.

**Step 4: Run CRC16 tests**

```bash
flutter test test/protocol/modbus_crc16_test.dart
```
Expected: ALL PASS

**Step 5: Write PDU codec failing tests**

```dart
// test/protocol/modbus_pdu_test.dart
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_pdu.dart';

void main() {
  group('ModbusPdu - Request encoding', () {
    test('FC03 read holding registers request', () {
      final pdu = ModbusPdu.readHoldingRegistersRequest(startAddress: 0, quantity: 10);
      expect(pdu, equals([0x03, 0x00, 0x00, 0x00, 0x0A]));
    });

    test('FC01 read coils request', () {
      final pdu = ModbusPdu.readCoilsRequest(startAddress: 0, quantity: 8);
      expect(pdu, equals([0x01, 0x00, 0x00, 0x00, 0x08]));
    });

    test('FC06 write single register request', () {
      final pdu = ModbusPdu.writeSingleRegisterRequest(address: 1, value: 0x1234);
      expect(pdu, equals([0x06, 0x00, 0x01, 0x12, 0x34]));
    });

    test('FC05 write single coil ON', () {
      final pdu = ModbusPdu.writeSingleCoilRequest(address: 5, value: true);
      expect(pdu, equals([0x05, 0x00, 0x05, 0xFF, 0x00]));
    });

    test('FC16 write multiple registers request', () {
      final pdu = ModbusPdu.writeMultipleRegistersRequest(
        startAddress: 0, values: [0x000A, 0x000B],
      );
      // FC16 + addr(2) + qty(2) + byteCount(1) + data(4)
      expect(pdu, equals([0x10, 0x00, 0x00, 0x00, 0x02, 0x04, 0x00, 0x0A, 0x00, 0x0B]));
    });
  });

  group('ModbusPdu - Response decoding', () {
    test('FC03 response with 10 registers', () {
      // FC03, byteCount=20, then 10x 2-byte values
      final response = Uint8List.fromList([
        0x03, 0x14, // FC03, 20 bytes
        0x00, 0x01, 0x00, 0x02, 0x00, 0x03, 0x00, 0x04, 0x00, 0x05,
        0x00, 0x06, 0x00, 0x07, 0x00, 0x08, 0x00, 0x09, 0x00, 0x0A,
      ]);
      final result = ModbusPdu.decodeReadRegistersResponse(response);
      expect(result.functionCode, 0x03);
      expect(result.values, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    });

    test('FC01 response with 8 coils', () {
      // FC01, byteCount=1, coils byte = 0xA5 (10100101)
      final response = Uint8List.fromList([0x01, 0x01, 0xA5]);
      final result = ModbusPdu.decodeReadCoilsResponse(response, quantity: 8);
      expect(result.functionCode, 0x01);
      expect(result.coils, [true, false, true, false, false, true, false, true]);
    });

    test('exception response', () {
      final response = Uint8List.fromList([0x83, 0x02]); // FC03 error, illegal data address
      final result = ModbusPdu.decodeResponse(response);
      expect(result.isException, isTrue);
      expect(result.exceptionCode, 0x02);
    });
  });

  group('ModbusPdu - Slave response encoding', () {
    test('FC03 response encoding', () {
      final pdu = ModbusPdu.readHoldingRegistersResponse(values: [100, 200, 300]);
      // FC03 + byteCount(6) + 3 x 2-byte values
      expect(pdu, equals([0x03, 0x06, 0x00, 0x64, 0x00, 0xC8, 0x01, 0x2C]));
    });

    test('exception response encoding', () {
      final pdu = ModbusPdu.exceptionResponse(functionCode: 0x03, exceptionCode: 0x02);
      expect(pdu, equals([0x83, 0x02]));
    });
  });
}
```

**Step 6: Implement PDU codec**

```dart
// lib/protocol/modbus_pdu.dart
// Encodes/decodes Modbus PDU (Protocol Data Unit) — no transport framing.
// Used by both Master (request encoding, response decoding) and
// Slave (request decoding, response encoding).
```

Key classes:
- `ModbusPdu` — static methods for building request/response PDUs
- `ModbusPduResponse` — decoded response with functionCode, values/coils, isException

Implement all 8 function codes (FC01,02,03,04,05,06,15,16) for both request encoding and response decoding.

**Step 7: Run tests**

```bash
flutter test test/protocol/modbus_pdu_test.dart
```
Expected: ALL PASS

**Step 8: Commit**

```bash
git add -A && git commit -m "feat: implement CRC16 and PDU codec with tests"
```

---

### Task 4: TCP ADU Codec

**Files:**
- Create: `lib/protocol/modbus_tcp_adu.dart`
- Test: `test/protocol/modbus_tcp_adu_test.dart`

**Step 1: Write failing tests**

```dart
// test/protocol/modbus_tcp_adu_test.dart
void main() {
  group('ModbusTcpAdu', () {
    test('encode request with MBAP header', () {
      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final adu = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: 1,
        pdu: pdu,
      );
      // MBAP: txId(2) + protoId(2) + length(2) + unitId(1) + PDU
      expect(adu, equals([
        0x00, 0x01, // Transaction ID = 1
        0x00, 0x00, // Protocol ID = 0 (Modbus)
        0x00, 0x06, // Length = 1 (unitId) + 5 (PDU)
        0x01,       // Unit ID = 1
        0x03, 0x00, 0x00, 0x00, 0x0A, // PDU
      ]));
    });

    test('decode response extracts PDU and unit ID', () {
      final frame = Uint8List.fromList([
        0x00, 0x01, 0x00, 0x00, 0x00, 0x17, 0x01,
        0x03, 0x14,
        0x00, 0x01, 0x00, 0x02, 0x00, 0x03, 0x00, 0x04, 0x00, 0x05,
        0x00, 0x06, 0x00, 0x07, 0x00, 0x08, 0x00, 0x09, 0x00, 0x0A,
      ]);
      final result = ModbusTcpAdu.decode(frame);
      expect(result.transactionId, 1);
      expect(result.unitId, 1);
      expect(result.pdu.length, 22); // FC + byteCount + 20 bytes data
    });
  });
}
```

**Step 2: Implement TCP ADU**

```dart
// lib/protocol/modbus_tcp_adu.dart
// Handles MBAP header encoding/decoding for Modbus TCP.
// MBAP: Transaction ID (2) + Protocol ID (2) + Length (2) + Unit ID (1)
```

**Step 3: Run tests, verify pass**

```bash
flutter test test/protocol/modbus_tcp_adu_test.dart
```

**Step 4: Commit**

```bash
git add -A && git commit -m "feat: implement Modbus TCP ADU (MBAP header) codec"
```

---

### Task 5: RTU ADU Codec

**Files:**
- Create: `lib/protocol/modbus_rtu_adu.dart`
- Test: `test/protocol/modbus_rtu_adu_test.dart`

**Step 1: Write failing tests**

```dart
// test/protocol/modbus_rtu_adu_test.dart
void main() {
  group('ModbusRtuAdu', () {
    test('encode request with address and CRC', () {
      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final adu = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);
      // Address(1) + PDU(5) + CRC(2) = 8 bytes
      expect(adu.length, 8);
      expect(adu[0], 1); // Slave address
      expect(adu.sublist(1, 6), equals(pdu));
      expect(ModbusCrc16.verify(adu), isTrue);
    });

    test('decode response extracts address and PDU', () {
      // Build a valid RTU frame
      final pdu = Uint8List.fromList([0x03, 0x04, 0x00, 0x01, 0x00, 0x02]);
      final frame = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);
      final result = ModbusRtuAdu.decode(frame);
      expect(result.slaveAddress, 1);
      expect(result.pdu, equals(pdu));
    });

    test('decode rejects bad CRC', () {
      final frame = Uint8List.fromList([0x01, 0x03, 0x04, 0x00, 0x01, 0x00, 0x02, 0xFF, 0xFF]);
      expect(() => ModbusRtuAdu.decode(frame), throwsA(isA<ModbusException>()));
    });
  });
}
```

**Step 2: Implement RTU ADU**

```dart
// lib/protocol/modbus_rtu_adu.dart
// Handles RTU frame encoding/decoding: SlaveAddress(1) + PDU + CRC16(2)
```

**Step 3: Run tests, verify pass**

```bash
flutter test test/protocol/modbus_rtu_adu_test.dart
```

**Step 4: Commit**

```bash
git add -A && git commit -m "feat: implement Modbus RTU ADU codec with CRC16"
```

---

## Phase 2: Transport Layer

### Task 6: Transport Interface + TCP Transport

**Files:**
- Create: `lib/transport/modbus_transport.dart`
- Create: `lib/transport/tcp_transport.dart`
- Test: `test/transport/tcp_transport_test.dart`

**Step 1: Define transport interface**

```dart
// lib/transport/modbus_transport.dart
import 'dart:typed_data';

/// Connection parameters for all transport types
class TransportConfig {
  final String host;
  final int port;
  final Duration timeout;
  final bool autoReconnect;
  // BLE-specific fields
  final String? bleDeviceId;
  final String? bleServiceUuid;
  final String? bleCharUuid;

  const TransportConfig({
    this.host = '192.168.1.1',
    this.port = 502,
    this.timeout = const Duration(milliseconds: 1000),
    this.autoReconnect = true,
    this.bleDeviceId,
    this.bleServiceUuid,
    this.bleCharUuid,
  });
}

/// Abstract transport — implemented by TCP, UDP, BLE, etc.
abstract class ModbusTransport {
  Future<void> connect(TransportConfig config);
  Future<void> disconnect();
  Future<Uint8List> sendAndReceive(Uint8List data, {Duration? timeout});
  bool get isConnected;
  Stream<Uint8List> get onData; // For slave mode - incoming raw data
  Stream<bool> get onConnectionChanged;
}
```

**Step 2: Implement TCP transport**

```dart
// lib/transport/tcp_transport.dart
// Uses dart:io Socket for TCP connections.
// Master mode: sendAndReceive sends data, waits for response with timeout.
// Slave mode: binds a ServerSocket, streams incoming data.
```

Key implementation details:
- `connect()` creates a `Socket` connection
- `sendAndReceive()` writes to socket, reads response with timeout
- For Slave mode: `TcpServerTransport` extends with `ServerSocket.bind()` and accepts multiple clients
- Buffer incoming data, handle TCP stream fragmentation using MBAP length field

**Step 3: Write integration-style test (using loopback)**

```dart
// test/transport/tcp_transport_test.dart
// Test TCP transport by creating a ServerSocket on localhost, connecting to it,
// and verifying send/receive works correctly.
void main() {
  test('TCP transport send and receive on loopback', () async {
    // Start a simple echo server on localhost
    final server = await ServerSocket.bind('127.0.0.1', 0);
    server.listen((client) {
      client.listen((data) => client.add(data)); // Echo back
    });

    final transport = TcpTransport();
    await transport.connect(TransportConfig(
      host: '127.0.0.1',
      port: server.port,
    ));

    expect(transport.isConnected, isTrue);

    final request = Uint8List.fromList([0x01, 0x02, 0x03]);
    final response = await transport.sendAndReceive(request);
    expect(response, equals(request)); // Echo

    await transport.disconnect();
    expect(transport.isConnected, isFalse);
    await server.close();
  });
}
```

**Step 4: Run tests**

```bash
flutter test test/transport/tcp_transport_test.dart
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: implement transport interface and TCP transport"
```

---

### Task 7: UDP Transport

**Files:**
- Create: `lib/transport/udp_transport.dart`
- Test: `test/transport/udp_transport_test.dart`

**Step 1: Implement UDP transport**

```dart
// lib/transport/udp_transport.dart
// Uses RawDatagramSocket for UDP communication.
// sendAndReceive: sends datagram, waits for response with timeout.
// Slave mode: binds socket, streams incoming datagrams.
```

**Step 2: Write loopback test similar to TCP**

**Step 3: Run tests, commit**

```bash
git add -A && git commit -m "feat: implement UDP transport"
```

---

### Task 8: RTU over TCP Transport

**Files:**
- Create: `lib/transport/rtu_over_tcp_transport.dart`
- Test: `test/transport/rtu_over_tcp_transport_test.dart`

**Step 1: Implement RTU over TCP**

This is a thin wrapper around `TcpTransport` that:
- On send: wraps PDU in RTU ADU (address + CRC), sends over TCP
- On receive: reads from TCP, validates CRC, strips RTU framing

Note: RTU over UDP is the same pattern with `UdpTransport` as the base. Implement `RtuOverUdpTransport` similarly.

**Step 2: Write test, run, commit**

```bash
git add -A && git commit -m "feat: implement RTU over TCP/UDP transport"
```

---

### Task 9: BLE Transport

**Files:**
- Create: `lib/transport/ble_transport.dart`
- Test: `test/transport/ble_transport_test.dart` (mock-based)

**Step 1: Implement BLE transport**

```dart
// lib/transport/ble_transport.dart
// Uses flutter_blue_plus to communicate with BLE-to-RS485 adapters.
//
// Flow:
// 1. Scan for devices
// 2. Connect to selected device
// 3. Discover services, find the UART-like characteristic (configurable UUID)
// 4. Write RTU frames to the characteristic
// 5. Listen for notifications on the characteristic for responses
//
// The BLE adapter transparently bridges data to/from the RS485 bus.
// Data is Modbus RTU format (address + PDU + CRC16).
```

Key details:
- `connect()`: scan → connect → discover services → find characteristic
- `sendAndReceive()`: write to characteristic, wait for notification with timeout
- Handle BLE MTU (typically 20 bytes default, request larger), may need to chunk data
- BLE data comes as RTU frames — same as serial

**Step 2: Write mock-based test**

Since BLE requires hardware, test with mockito mocking `FlutterBluePlus` interactions. Test the frame assembly/disassembly logic.

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: implement BLE serial transport"
```

---

## Phase 3: Services

### Task 10: Modbus Master Service

**Files:**
- Create: `lib/services/modbus_master.dart`
- Test: `test/services/modbus_master_test.dart`

**Step 1: Write failing tests**

```dart
// test/services/modbus_master_test.dart
void main() {
  late MockModbusTransport mockTransport;
  late ModbusMaster master;

  setUp(() {
    mockTransport = MockModbusTransport();
    master = ModbusMaster(transport: mockTransport);
  });

  group('readHoldingRegisters', () {
    test('sends correct TCP frame and decodes response', () async {
      // Mock transport returns a valid TCP response
      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => Uint8List.fromList([
        0x00, 0x01, 0x00, 0x00, 0x00, 0x07, 0x01, // MBAP
        0x03, 0x04, 0x00, 0x64, 0x00, 0xC8,         // PDU: FC03, 4 bytes, [100, 200]
      ]));

      final values = await master.readHoldingRegisters(
        slaveId: 1, startAddress: 0, quantity: 2,
      );

      expect(values, [100, 200]);
    });

    test('throws on exception response', () async {
      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => Uint8List.fromList([
        0x00, 0x01, 0x00, 0x00, 0x00, 0x03, 0x01,
        0x83, 0x02, // Exception: illegal data address
      ]));

      expect(
        () => master.readHoldingRegisters(slaveId: 1, startAddress: 0, quantity: 2),
        throwsA(isA<ModbusException>()),
      );
    });
  });

  group('writeSingleRegister', () {
    test('sends FC06 and verifies echo response', () async {
      when(mockTransport.sendAndReceive(any, timeout: anyNamed('timeout')))
          .thenAnswer((_) async => Uint8List.fromList([
        0x00, 0x01, 0x00, 0x00, 0x00, 0x06, 0x01,
        0x06, 0x00, 0x01, 0x12, 0x34,
      ]));

      await master.writeSingleRegister(slaveId: 1, address: 1, value: 0x1234);
      // No exception = success
    });
  });
}
```

**Step 2: Implement ModbusMaster**

```dart
// lib/services/modbus_master.dart
class ModbusMaster {
  final ModbusTransport transport;
  final bool useTcpAdu; // true for TCP/UDP, false for RTU
  int _transactionId = 0;

  ModbusMaster({required this.transport, this.useTcpAdu = true});

  Future<List<int>> readHoldingRegisters({
    required int slaveId,
    required int startAddress,
    required int quantity,
    Duration? timeout,
  }) async {
    final pdu = ModbusPdu.readHoldingRegistersRequest(
      startAddress: startAddress, quantity: quantity,
    );
    final responsePdu = await _sendRequest(slaveId, pdu, timeout: timeout);
    final result = ModbusPdu.decodeReadRegistersResponse(responsePdu);
    if (result.isException) throw ModbusException(result.exceptionCode!);
    return result.values!;
  }

  // Similarly: readCoils, readDiscreteInputs, readInputRegisters,
  // writeSingleCoil, writeSingleRegister, writeMultipleCoils, writeMultipleRegisters

  Future<Uint8List> _sendRequest(int slaveId, Uint8List pdu, {Duration? timeout}) async {
    final Uint8List frame;
    if (useTcpAdu) {
      frame = ModbusTcpAdu.encode(transactionId: ++_transactionId, unitId: slaveId, pdu: pdu);
    } else {
      frame = ModbusRtuAdu.encode(slaveAddress: slaveId, pdu: pdu);
    }
    final response = await transport.sendAndReceive(frame, timeout: timeout);
    if (useTcpAdu) {
      return ModbusTcpAdu.decode(response).pdu;
    } else {
      return ModbusRtuAdu.decode(response).pdu;
    }
  }
}
```

**Step 3: Run tests**

```bash
flutter test test/services/modbus_master_test.dart
```

**Step 4: Commit**

```bash
git add -A && git commit -m "feat: implement ModbusMaster service with all FC operations"
```

---

### Task 11: Modbus Slave Service

**Files:**
- Create: `lib/services/modbus_slave.dart`
- Test: `test/services/modbus_slave_test.dart`

**Step 1: Write failing tests**

```dart
// test/services/modbus_slave_test.dart
void main() {
  late ModbusSlave slave;

  setUp(() {
    slave = ModbusSlave(slaveId: 1);
    // Pre-populate holding registers
    slave.setHoldingRegisters(0, [100, 200, 300, 400, 500]);
  });

  test('handles FC03 read holding registers', () {
    final requestPdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x03]);
    final responsePdu = slave.processRequest(requestPdu);
    // FC03 + byteCount(6) + 3 values
    expect(responsePdu, equals([0x03, 0x06, 0x00, 0x64, 0x00, 0xC8, 0x01, 0x2C]));
  });

  test('handles FC06 write single register', () {
    final requestPdu = Uint8List.fromList([0x06, 0x00, 0x02, 0x03, 0xE8]);
    final responsePdu = slave.processRequest(requestPdu);
    // Echo back the request
    expect(responsePdu, equals(requestPdu));
    // Verify value was written
    expect(slave.getHoldingRegister(2), 1000);
  });

  test('returns exception for invalid address', () {
    final requestPdu = Uint8List.fromList([0x03, 0xFF, 0xFF, 0x00, 0x01]);
    final responsePdu = slave.processRequest(requestPdu);
    expect(responsePdu[0], 0x83); // FC03 + 0x80
    expect(responsePdu[1], 0x02); // Illegal data address
  });

  test('ignores requests for different slave ID', () {
    // The slave service only processes matching IDs - caller is responsible for filtering
    slave.setCoils(0, [true, false, true]);
    final requestPdu = Uint8List.fromList([0x01, 0x00, 0x00, 0x00, 0x03]);
    final responsePdu = slave.processRequest(requestPdu);
    expect(responsePdu[0], 0x01); // FC01
    // Coil data byte: bit0=1, bit1=0, bit2=1 = 0x05
    expect(responsePdu[2], 0x05);
  });
}
```

**Step 2: Implement ModbusSlave**

```dart
// lib/services/modbus_slave.dart
class ModbusSlave {
  final int slaveId;

  // Data areas - simple List<int> storage
  final List<bool> _coils;
  final List<bool> _discreteInputs;
  final List<int> _inputRegisters;
  final List<int> _holdingRegisters;

  // Callbacks for UI notification
  void Function(int address, int value)? onRegisterWritten;
  void Function(Uint8List request, Uint8List response)? onRequestProcessed;

  ModbusSlave({
    required this.slaveId,
    int coilCount = 65536,
    int discreteInputCount = 65536,
    int inputRegisterCount = 65536,
    int holdingRegisterCount = 65536,
  }) : _coils = List.filled(coilCount, false),
       _discreteInputs = List.filled(discreteInputCount, false),
       _inputRegisters = List.filled(inputRegisterCount, 0),
       _holdingRegisters = List.filled(holdingRegisterCount, 0);

  /// Process an incoming Modbus PDU request, return response PDU
  Uint8List processRequest(Uint8List requestPdu) {
    final fc = requestPdu[0];
    switch (fc) {
      case 0x01: return _handleReadCoils(requestPdu);
      case 0x02: return _handleReadDiscreteInputs(requestPdu);
      case 0x03: return _handleReadHoldingRegisters(requestPdu);
      case 0x04: return _handleReadInputRegisters(requestPdu);
      case 0x05: return _handleWriteSingleCoil(requestPdu);
      case 0x06: return _handleWriteSingleRegister(requestPdu);
      case 0x0F: return _handleWriteMultipleCoils(requestPdu);
      case 0x10: return _handleWriteMultipleRegisters(requestPdu);
      default: return ModbusPdu.exceptionResponse(functionCode: fc, exceptionCode: 0x01);
    }
  }

  // Setter methods for UI editing
  void setHoldingRegisters(int start, List<int> values) { ... }
  void setCoils(int start, List<bool> values) { ... }
  int getHoldingRegister(int address) => _holdingRegisters[address];
  // etc.
}
```

**Step 3: Run tests**

```bash
flutter test test/services/modbus_slave_test.dart
```

**Step 4: Implement SlaveServer — the listener that accepts connections**

```dart
// Add to lib/services/modbus_slave.dart or create lib/services/slave_server.dart
class SlaveServer {
  final Map<int, ModbusSlave> _slaves; // slaveId → ModbusSlave
  final ModbusTransport transport;
  final bool useTcpAdu;

  /// Start listening for incoming connections/requests
  Future<void> start() async {
    transport.onData.listen((data) {
      // Decode ADU → extract slaveId + PDU
      // Find matching slave
      // Process request → encode response ADU → send back
    });
  }

  Future<void> stop() async { ... }
}
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: implement ModbusSlave service and SlaveServer"
```

---

## Phase 4: State Management (Riverpod)

### Task 12: Connection and Log Providers

**Files:**
- Create: `lib/providers/connection_provider.dart`
- Create: `lib/providers/log_provider.dart`

**Step 1: Implement connection provider**

```dart
// lib/providers/connection_provider.dart
// Manages transport lifecycle, connection state, and exposes connection status.

@riverpod
class ConnectionNotifier extends _$ConnectionNotifier {
  ModbusTransport? _transport;

  @override
  ConnectionState build() => const ConnectionState.disconnected();

  Future<void> connect(ConnectionConfig config) async {
    state = const ConnectionState.connecting();
    _transport = _createTransport(config.type);
    try {
      await _transport!.connect(TransportConfig.fromConfig(config));
      state = ConnectionState.connected(config: config);
    } catch (e) {
      state = ConnectionState.error(message: e.toString());
    }
  }

  Future<void> disconnect() async { ... }
  ModbusTransport? get transport => _transport;
}
```

**Step 2: Implement log provider**

```dart
// lib/providers/log_provider.dart
// Circular buffer of LogEntry items, max 10000.
// Provides filtered views (tx only, rx only, errors only).

@riverpod
class LogNotifier extends _$LogNotifier {
  @override
  List<LogEntry> build() => [];

  void addEntry(LogEntry entry) {
    state = [...state.takeLast(9999), entry];
  }

  void clear() => state = [];
}
```

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: add connection and log Riverpod providers"
```

---

### Task 13: Poll and Slave Providers

**Files:**
- Create: `lib/providers/poll_provider.dart`
- Create: `lib/providers/slave_provider.dart`

**Step 1: Implement poll provider**

```dart
// lib/providers/poll_provider.dart
// Manages list of PollDefinitions, their live data, and polling timers.

@riverpod
class PollSessionNotifier extends _$PollSessionNotifier {
  ModbusMaster? _master;
  final Map<String, Timer> _pollTimers = {};

  @override
  PollSessionState build() => const PollSessionState();

  void addDefinition(PollDefinition def) { ... }
  void removeDefinition(String id) { ... }

  void startPolling(String definitionId) {
    // Create periodic timer that calls master.readXxx
    // Update state with new register values on each poll
    // Log each tx/rx to log provider
  }

  void stopPolling(String definitionId) { ... }
  void singleRead(String definitionId) { ... }

  Future<void> writeRegister(int slaveId, int address, int value) { ... }
}
```

**Step 2: Implement slave provider**

```dart
// lib/providers/slave_provider.dart
// Manages SlaveServer instance and slave configurations.

@riverpod
class SlaveSessionNotifier extends _$SlaveSessionNotifier {
  SlaveServer? _server;

  @override
  SlaveSessionState build() => const SlaveSessionState();

  void addSlave(SlaveConfig config) { ... }
  void removeSlave(String id) { ... }

  Future<void> startListening(ConnectionConfig config) {
    // Create transport, start SlaveServer
  }

  Future<void> stopListening() { ... }

  void setRegisterValue(int slaveId, DataArea area, int address, int value) {
    // Update slave's data area, notify UI
  }
}
```

**Step 3: Run build_runner for generated Riverpod code**

```bash
dart run build_runner build --delete-conflicting-outputs
```

**Step 4: Commit**

```bash
git add -A && git commit -m "feat: add poll and slave Riverpod providers"
```

---

## Phase 5: UI

### Task 14: App Shell and Navigation

**Files:**
- Modify: `lib/main.dart`
- Create: `lib/app.dart`
- Create: `lib/pages/poll_page.dart` (scaffold)
- Create: `lib/pages/slave_page.dart` (scaffold)
- Create: `lib/pages/log_page.dart` (scaffold)
- Create: `lib/pages/settings_page.dart` (scaffold)

**Step 1: Set up main.dart with ProviderScope**

```dart
// lib/main.dart
void main() {
  runApp(const ProviderScope(child: ModbusToolApp()));
}
```

**Step 2: Create app.dart with bottom navigation**

```dart
// lib/app.dart
class ModbusToolApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modbus Tool',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget { ... }
// Bottom nav: Poll, Slave, Log, Settings
// Uses IndexedStack to preserve page state
```

**Step 3: Create page scaffolds** — each page is a placeholder `Scaffold` with an AppBar showing the page name.

**Step 4: Run the app**

```bash
flutter run
```
Verify: app launches with 4-tab bottom navigation, each tab shows its name.

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: add app shell with bottom navigation and page scaffolds"
```

---

### Task 15: Connection Settings Page

**Files:**
- Modify: `lib/pages/settings_page.dart`
- Create: `lib/widgets/connection_form.dart`

**Step 1: Build connection form widget**

Fields by connection type:
- **TCP/UDP/RTU-over-TCP/RTU-over-UDP**: Host (TextField), Port (TextField), Timeout (Slider/TextField), Auto-reconnect (Switch)
- **BLE**: Scan button, device list, Service UUID, Characteristic UUID, Baud rate dropdown

Top: `SegmentedButton` for connection type selection.
Bottom: Connect/Disconnect button, Save Profile button.

**Step 2: Wire up to ConnectionNotifier**

- Connect button calls `ref.read(connectionProvider.notifier).connect(config)`
- Show connection state via `ref.watch(connectionProvider)`

**Step 3: Implement profile management**

- Profile list (dropdown or list tiles)
- Save current config as named profile
- Load/delete profiles
- Store in `shared_preferences` as JSON

**Step 4: Run app, verify connection UI**

```bash
flutter run
```

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: implement connection settings page with profile management"
```

---

### Task 16: Register Table Widget

**Files:**
- Create: `lib/widgets/register_table.dart`
- Create: `lib/widgets/format_selector.dart`

**Step 1: Build RegisterTable widget**

A reusable widget used by both Poll and Slave pages.

```dart
class RegisterTable extends StatelessWidget {
  final List<RegisterValue> registers;
  final DataFormat defaultFormat;
  final bool editable; // true for Slave, false for Poll (use write dialog instead)
  final void Function(int address, int newValue)? onValueChanged;
  final void Function(int address)? onTap;
  final void Function(int address)? onLongPress; // Format selector
```

Display columns:
- Address (with device address notation: 40001, 30001, etc.)
- Value (formatted per DataFormat)
- Hex value
- Alias (editable text)

Use `DataTable` or custom `ListView.builder` for performance with many rows.

**Step 2: Build FormatSelector popup**

Long-press a cell → shows popup to select DataFormat for that register.
For 32-bit formats, two consecutive registers are combined.

**Step 3: Implement value formatting logic**

```dart
String formatValue(int rawValue, DataFormat format, {int? nextRegisterValue}) {
  switch (format) {
    case DataFormat.signed16:
      return (rawValue > 32767 ? rawValue - 65536 : rawValue).toString();
    case DataFormat.unsigned16:
      return rawValue.toString();
    case DataFormat.hex:
      return rawValue.toRadixString(16).toUpperCase().padLeft(4, '0');
    case DataFormat.float32be:
      // Combine rawValue (high word) + nextRegisterValue (low word) into float
      // Use ByteData for conversion
    // ... other formats
  }
}
```

**Step 4: Commit**

```bash
git add -A && git commit -m "feat: add register table widget with format selection"
```

---

### Task 17: Poll Page

**Files:**
- Modify: `lib/pages/poll_page.dart`
- Create: `lib/widgets/connection_status_bar.dart`
- Create: `lib/widgets/poll_definition_dialog.dart`

**Step 1: Build connection status bar**

Thin bar at top showing: connection type icon + address:port + status indicator (green/red dot).

**Step 2: Build poll definition dialog**

Dialog to add/edit a read definition:
- Slave ID (1-255)
- Function Code (dropdown: FC01-04)
- Start Address (0-65535)
- Quantity (1-125 for registers, 1-2000 for coils)
- Poll Interval (ms)
- Name (optional)

**Step 3: Assemble Poll page**

```dart
// lib/pages/poll_page.dart
// Structure:
// - ConnectionStatusBar (top)
// - TabBar for read definitions + add button
// - TabBarView containing RegisterTable for each definition
// - Bottom bar: Tx count | Err count | [Pause] [Single Read]
```

Wire up to `PollSessionNotifier`:
- Tab data comes from provider's poll definitions
- Register values update in real-time from polling
- Pause/Resume toggles the poll timer

**Step 4: Implement write dialog**

Tap a register → `WriteDialog`:
- Shows current value
- Input field for new value
- Toggle: Write Single (FC06) / Write Multiple (FC16)
- For coils: toggle switch instead of number input

**Step 5: Run and verify**

```bash
flutter run
```

**Step 6: Commit**

```bash
git add -A && git commit -m "feat: implement Poll page with register table and write dialog"
```

---

### Task 18: Slave Page

**Files:**
- Modify: `lib/pages/slave_page.dart`
- Create: `lib/widgets/slave_setup_dialog.dart`

**Step 1: Build slave setup dialog**

Dialog to add a new Slave:
- Slave ID (1-255)
- Data area sizes (coils, DI, IR, HR counts)

**Step 2: Assemble Slave page**

```dart
// lib/pages/slave_page.dart
// Structure:
// - Listen status bar (protocol, port, connection count)
// - TabBar for slave instances + add button
// - Segmented button: Coils | DI | IR | HR
// - RegisterTable (editable=true)
// - Bottom bar: Request count | Error count | [Start/Stop Listening]
```

**Step 3: Wire up to SlaveSessionNotifier**

- Start/Stop listening button
- Tap value cell → inline edit
- Values update when Master writes to them (highlight animation)

**Step 4: Implement auto-increment mode**

Long-press a register → options: Static / Auto-increment / Auto-decrement / Random
Uses a periodic timer to update values.

**Step 5: Run and verify**

**Step 6: Commit**

```bash
git add -A && git commit -m "feat: implement Slave page with editable registers and auto-increment"
```

---

### Task 19: Communication Log Page

**Files:**
- Modify: `lib/pages/log_page.dart`

**Step 1: Build log page**

```dart
// lib/pages/log_page.dart
// Structure:
// - Filter chips: All | Tx | Rx | Errors
// - Action buttons: Clear | Pause | Search toggle
// - ListView.builder of log entries
// - Each entry: timestamp + direction icon + hex data (monospace font)
```

Use `ListView.builder` for performance (up to 10000 entries).
Monospace font for hex data display.
Auto-scroll to bottom when new entries arrive (unless user has scrolled up).

**Step 2: Wire up to LogNotifier**

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: implement communication log page"
```

---

### Task 20: Real-time Chart

**Files:**
- Create: `lib/widgets/realtime_chart.dart`
- Create: `lib/pages/chart_page.dart` or embed as modal/bottom sheet

**Step 1: Implement real-time chart widget**

```dart
// lib/widgets/realtime_chart.dart
// Uses fl_chart LineChart.
// - Up to 8 series, each tracking one register address
// - X axis: time (auto-scrolling window, e.g., last 60 seconds)
// - Y axis: register value (auto-scale)
// - Legend showing register address + current value + color
```

**Step 2: Add chart access from Poll page**

FAB or menu item on Poll page → opens chart as a bottom sheet or full page.
User selects which registers to plot.

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: add real-time chart with fl_chart"
```

---

## Phase 6: Polish

### Task 21: Configuration Persistence

**Files:**
- Create: `lib/services/config_storage.dart`
- Create: `lib/providers/settings_provider.dart`

**Step 1: Implement config storage**

```dart
// lib/services/config_storage.dart
class ConfigStorage {
  // Save/load profiles as JSON files in app documents directory
  Future<void> saveProfile(String name, AppConfig config) async { ... }
  Future<AppConfig?> loadProfile(String name) async { ... }
  Future<List<String>> listProfiles() async { ... }
  Future<void> deleteProfile(String name) async { ... }

  // Auto-save/restore last session
  Future<void> saveLastSession(AppConfig config) async { ... }
  Future<AppConfig?> loadLastSession() async { ... }
}
```

`AppConfig` includes: ConnectionConfig + List<PollDefinition> + List<SlaveConfig> + aliases.

**Step 2: Wire up auto-save on app pause, auto-restore on launch**

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: implement configuration persistence with profiles"
```

---

### Task 22: Data Export

**Files:**
- Create: `lib/services/data_export.dart`

**Step 1: Implement CSV export**

```dart
// lib/services/data_export.dart
class DataExport {
  /// Export current register snapshot to CSV
  static Future<File> exportSnapshot(List<RegisterValue> registers) async { ... }

  /// Export log history to CSV
  static Future<File> exportLog(List<LogEntry> entries) async { ... }
}
```

**Step 2: Add export buttons to Poll page and Log page**

Use `share_plus` to open system share sheet with the generated CSV file.

**Step 3: Commit**

```bash
git add -A && git commit -m "feat: implement CSV data export with share sheet"
```

---

### Task 23: Internationalization (i18n)

**Files:**
- Create: `lib/l10n/app_en.arb`
- Create: `lib/l10n/app_zh.arb`
- Modify: `lib/app.dart` (add localizations delegates)
- Modify: `pubspec.yaml` (enable generate: true)

**Step 1: Create ARB files**

```json
// lib/l10n/app_en.arb
{
  "appTitle": "Modbus Tool",
  "pollTab": "Poll",
  "slaveTab": "Slave",
  "logTab": "Log",
  "settingsTab": "Settings",
  "connect": "Connect",
  "disconnect": "Disconnect",
  "startListening": "Start Listening",
  "stopListening": "Stop Listening",
  // ... all UI strings
}
```

```json
// lib/l10n/app_zh.arb
{
  "appTitle": "Modbus \u5de5\u5177",
  "pollTab": "\u8f6e\u8be2",
  "slaveTab": "\u4ece\u7ad9",
  "logTab": "\u65e5\u5fd7",
  "settingsTab": "\u8bbe\u7f6e",
  "connect": "\u8fde\u63a5",
  "disconnect": "\u65ad\u5f00",
  "startListening": "\u5f00\u59cb\u76d1\u542c",
  "stopListening": "\u505c\u6b62\u76d1\u542c",
  // ...
}
```

**Step 2: Enable flutter_localizations in app.dart**

**Step 3: Add language switch in settings page**

**Step 4: Replace all hardcoded strings with localized references**

**Step 5: Commit**

```bash
git add -A && git commit -m "feat: add Chinese/English internationalization"
```

---

### Task 24: Final Integration and Testing

**Step 1: End-to-end test — Master ↔ Slave loopback**

Create a test that starts a Slave on localhost, then connects a Master to it, polls registers, writes values, and verifies everything works end-to-end through the full stack.

```dart
// test/integration/master_slave_test.dart
void main() {
  test('master reads from slave over TCP loopback', () async {
    // Start slave server on localhost
    final slave = ModbusSlave(slaveId: 1);
    slave.setHoldingRegisters(0, [111, 222, 333]);
    final server = SlaveServer(slaves: {1: slave}, ...);
    await server.start(port: 0); // random port

    // Connect master
    final master = ModbusMaster(transport: TcpTransport());
    await master.transport.connect(TransportConfig(host: '127.0.0.1', port: server.port));

    // Read registers
    final values = await master.readHoldingRegisters(slaveId: 1, startAddress: 0, quantity: 3);
    expect(values, [111, 222, 333]);

    // Write and read back
    await master.writeSingleRegister(slaveId: 1, address: 0, value: 999);
    final updated = await master.readHoldingRegisters(slaveId: 1, startAddress: 0, quantity: 1);
    expect(updated, [999]);

    await master.transport.disconnect();
    await server.stop();
  });
}
```

**Step 2: Run all tests**

```bash
flutter test
```

**Step 3: Build and verify on device/simulator**

```bash
flutter build ios --debug
flutter build apk --debug
```

**Step 4: Final commit**

```bash
git add -A && git commit -m "feat: add integration tests and finalize Modbus Tool v1.0"
```

---

## Summary

| Phase | Tasks | Key Deliverables |
|-------|-------|-----------------|
| 1. Foundation | 1-5 | Project scaffolding, models, CRC16, PDU codec, TCP/RTU ADU |
| 2. Transport | 6-9 | TCP, UDP, RTU-over-TCP, BLE transports |
| 3. Services | 10-11 | ModbusMaster (poll/read/write), ModbusSlave (listen/respond) |
| 4. State | 12-13 | Riverpod providers for connection, poll, slave, log |
| 5. UI | 14-20 | App shell, settings, poll page, slave page, log, chart |
| 6. Polish | 21-24 | Config persistence, data export, i18n, integration tests |

**Total: 24 tasks across 6 phases**

Dependencies:
- Phase 2 depends on Phase 1 (protocol layer)
- Phase 3 depends on Phase 2 (transport layer)
- Phase 4 depends on Phase 3 (services)
- Phase 5 depends on Phase 4 (state management)
- Phase 6 can partially parallelize with Phase 5
