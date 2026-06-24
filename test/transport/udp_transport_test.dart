import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';
import 'package:modbus_tool/transport/udp_transport.dart';

void main() {
  group('UdpTransport', () {
    test('connect and disconnect', () async {
      // Start a UDP "server" to have a target.
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);

      final transport = UdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );
      expect(transport.isConnected, isTrue);

      await transport.disconnect();
      expect(transport.isConnected, isFalse);

      server.close();
    });

    test('onConnectionChanged emits true then false', () async {
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);

      final transport = UdpTransport();
      final states = <bool>[];
      transport.onConnectionChanged.listen(states.add);

      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );
      await transport.disconnect();

      // Allow stream events to propagate.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states, [true, false]);

      server.close();
    });

    test('sendAndReceive on loopback', () async {
      // Echo server: receives a datagram and sends it back.
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);
      server.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = server.receive();
          if (datagram != null) {
            server.send(datagram.data, datagram.address, datagram.port);
          }
        }
      });

      final transport = UdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      final testData = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x0A]);
      final response = await transport.sendAndReceive(testData);
      expect(response, equals(testData));

      await transport.disconnect();
      server.close();
    });

    test('sendAndReceive times out', () async {
      // Server that never responds.
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);

      final transport = UdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      await expectLater(
        () => transport.sendAndReceive(
          Uint8List.fromList([0x01, 0x02, 0x03]),
          timeout: const Duration(milliseconds: 100),
        ),
        throwsA(isA<TimeoutException>()),
      );

      await transport.disconnect();
      server.close();
    });

    test('sendAndReceive throws when not connected', () async {
      final transport = UdpTransport();

      expect(
        () => transport.sendAndReceive(Uint8List.fromList([0x00])),
        throwsA(isA<StateError>()),
      );
    });

    test('multiple sequential requests', () async {
      final server = await RawDatagramSocket.bind('127.0.0.1', 0);
      server.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = server.receive();
          if (datagram != null) {
            server.send(datagram.data, datagram.address, datagram.port);
          }
        }
      });

      final transport = UdpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      for (var i = 0; i < 5; i++) {
        final testData = Uint8List.fromList([0x01, 0x03, 0x00, i, 0x00, 0x01]);
        final response = await transport.sendAndReceive(testData);
        expect(response, equals(testData));
      }

      await transport.disconnect();
      server.close();
    });
  });

  group('UdpServerTransport', () {
    test('start and stop', () async {
      final serverTransport = UdpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );
      expect(serverTransport.isListening, isTrue);
      expect(serverTransport.port, greaterThan(0));

      await serverTransport.stop();
      expect(serverTransport.isListening, isFalse);
    });

    test('receives datagrams and emits requests', () async {
      final serverTransport = UdpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );
      expect(serverTransport.isListening, isTrue);

      final actualPort = serverTransport.port;

      // Listen for incoming requests before sending.
      final requestCompleter = Completer<(String, Uint8List)>();
      serverTransport.onRequest.listen((req) {
        if (!requestCompleter.isCompleted) {
          requestCompleter.complete(req);
        }
      });

      // Send a datagram from a client socket.
      final clientSocket = await RawDatagramSocket.bind('127.0.0.1', 0);
      final testData = Uint8List.fromList([0x01, 0x02, 0x03]);
      clientSocket.send(testData, InternetAddress('127.0.0.1'), actualPort);

      final (clientId, data) = await requestCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      expect(data, equals(testData));
      expect(clientId, isNotEmpty);
      expect(clientId, contains(':'));

      clientSocket.close();
      await serverTransport.stop();
    });

    test('sendResponse delivers datagram back to client', () async {
      final serverTransport = UdpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );

      final actualPort = serverTransport.port;

      // Set up request listener that echoes with a prefix.
      serverTransport.onRequest.listen((req) async {
        final (clientId, data) = req;
        final response = Uint8List.fromList([0xFF, ...data]);
        await serverTransport.sendResponse(clientId, response);
      });

      // Send a datagram from a client socket and wait for response.
      final clientSocket = await RawDatagramSocket.bind('127.0.0.1', 0);
      final responseCompleter = Completer<Uint8List>();
      clientSocket.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = clientSocket.receive();
          if (datagram != null && !responseCompleter.isCompleted) {
            responseCompleter.complete(Uint8List.fromList(datagram.data));
          }
        }
      });

      clientSocket.send(
        Uint8List.fromList([0x01, 0x02, 0x03]),
        InternetAddress('127.0.0.1'),
        actualPort,
      );

      final responseData = await responseCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      expect(responseData, equals([0xFF, 0x01, 0x02, 0x03]));

      clientSocket.close();
      await serverTransport.stop();
    });

    test('port getter throws when server not started', () {
      final serverTransport = UdpServerTransport();
      expect(() => serverTransport.port, throwsA(isA<StateError>()));
    });

    test('sendResponse throws when server not started', () async {
      final serverTransport = UdpServerTransport();
      expect(
        () => serverTransport.sendResponse(
          '127.0.0.1:9999',
          Uint8List.fromList([0x01]),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
