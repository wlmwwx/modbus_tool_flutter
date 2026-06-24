import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_crc16.dart';
import 'package:modbus_tool/protocol/modbus_rtu_adu.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';
import 'package:modbus_tool/transport/rtu_over_tcp_transport.dart';

void main() {
  group('RtuOverTcpTransport', () {
    test('connect and disconnect', () async {
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = RtuOverTcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );
      expect(transport.isConnected, isTrue);

      await transport.disconnect();
      expect(transport.isConnected, isFalse);

      await server.close();
    });

    test('onConnectionChanged emits true then false', () async {
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = RtuOverTcpTransport();
      final states = <bool>[];
      transport.onConnectionChanged.listen(states.add);

      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );
      await transport.disconnect();

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states, [true, false]);

      await server.close();
    });

    test('send RTU-framed request and receive echo', () async {
      // Echo server.
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = RtuOverTcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      // Build an RTU frame: address=1, function=3, start=0, count=10.
      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final rtuFrame = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);

      final response = await transport.sendAndReceive(
        rtuFrame,
        timeout: const Duration(seconds: 2),
      );
      expect(response, equals(rtuFrame));

      // Verify CRC integrity through the round-trip.
      expect(ModbusCrc16.verify(response), isTrue);

      await transport.disconnect();
      await server.close();
    });

    test('CRC integrity preserved through round-trip', () async {
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = RtuOverTcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      // Build several RTU frames and verify CRC survives the round-trip.
      for (var i = 0; i < 3; i++) {
        final pdu = Uint8List.fromList([0x03, 0x00, i, 0x00, 0x01]);
        final rtuFrame = ModbusRtuAdu.encode(slaveAddress: i + 1, pdu: pdu);

        final response = await transport.sendAndReceive(
          rtuFrame,
          timeout: const Duration(seconds: 2),
        );

        // Verify CRC is still valid.
        expect(ModbusCrc16.verify(response), isTrue);

        // Decode the RTU frame and verify contents.
        final decoded = ModbusRtuAdu.decode(response);
        expect(decoded.slaveAddress, equals(i + 1));
        expect(decoded.pdu, equals(pdu));
      }

      await transport.disconnect();
      await server.close();
    });

    test('sendAndReceive times out', () async {
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        // Intentionally silent.
      });

      final transport = RtuOverTcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final rtuFrame = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);

      await expectLater(
        () => transport.sendAndReceive(
          rtuFrame,
          timeout: const Duration(milliseconds: 100),
        ),
        throwsA(isA<TimeoutException>()),
      );

      await transport.disconnect();
      await server.close();
    });

    test('sendAndReceive throws when not connected', () async {
      final transport = RtuOverTcpTransport();

      expect(
        () => transport.sendAndReceive(Uint8List.fromList([0x00])),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('RtuOverUdpTransport', () {
    test('connect and disconnect', () async {
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);

      final transport = RtuOverUdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );
      expect(transport.isConnected, isTrue);

      await transport.disconnect();
      expect(transport.isConnected, isFalse);

      server.close();
    });

    test('send RTU-framed request over UDP and receive echo', () async {
      // UDP echo server.
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);
      server.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = server.receive();
          if (datagram != null) {
            server.send(datagram.data, datagram.address, datagram.port);
          }
        }
      });

      final transport = RtuOverUdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final rtuFrame = ModbusRtuAdu.encode(slaveAddress: 1, pdu: pdu);

      final response = await transport.sendAndReceive(rtuFrame);
      expect(response, equals(rtuFrame));

      // Verify CRC integrity through the round-trip.
      expect(ModbusCrc16.verify(response), isTrue);

      final decoded = ModbusRtuAdu.decode(response);
      expect(decoded.slaveAddress, equals(1));
      expect(decoded.pdu, equals(pdu));

      await transport.disconnect();
      server.close();
    });

    test('sendAndReceive times out', () async {
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);

      final transport = RtuOverUdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      await expectLater(
        () => transport.sendAndReceive(
          Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0A]),
          timeout: const Duration(milliseconds: 100),
        ),
        throwsA(isA<TimeoutException>()),
      );

      await transport.disconnect();
      server.close();
    });

    test('sendAndReceive throws when not connected', () async {
      final transport = RtuOverUdpTransport();

      expect(
        () => transport.sendAndReceive(Uint8List.fromList([0x00])),
        throwsA(isA<StateError>()),
      );
    });
  });
}
