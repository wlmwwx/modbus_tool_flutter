import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:modbus_tool/protocol/modbus_tcp_adu.dart';
import 'package:modbus_tool/transport/modbus_transport.dart';
import 'package:modbus_tool/transport/tcp_transport.dart';

void main() {
  group('TcpTransport', () {
    test('connect and disconnect', () async {
      // Start an echo server.
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = TcpTransport();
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

      final transport = TcpTransport();
      final states = <bool>[];
      transport.onConnectionChanged.listen(states.add);

      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );
      await transport.disconnect();

      // Allow stream events to propagate.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states, [true, false]);

      await server.close();
    });

    test('sendAndReceive on loopback', () async {
      // Echo server that returns whatever it receives.
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = TcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      // Build a valid Modbus TCP frame.
      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final request = ModbusTcpAdu.encode(
        transactionId: 1,
        unitId: 1,
        pdu: pdu,
      );

      final response = await transport.sendAndReceive(request);
      expect(response, equals(request));

      await transport.disconnect();
      await server.close();
    });

    test('sendAndReceive handles fragmented response', () async {
      // Server that sends the response in two chunks.
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) {
          // Send first 4 bytes, then the rest after a delay.
          client.add(data.sublist(0, 4));
          Future<void>.delayed(const Duration(milliseconds: 20)).then((_) {
            client.add(data.sublist(4));
          });
        });
      });

      final transport = TcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      final pdu = Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]);
      final request = ModbusTcpAdu.encode(
        transactionId: 2,
        unitId: 1,
        pdu: pdu,
      );

      final response = await transport.sendAndReceive(
        request,
        timeout: const Duration(seconds: 2),
      );
      expect(response, equals(request));

      await transport.disconnect();
      await server.close();
    });

    test('sendAndReceive times out', () async {
      // Server that never responds.
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        // Intentionally silent.
      });

      final transport = TcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      await expectLater(
        () => transport.sendAndReceive(
          Uint8List.fromList([
            0x00, 0x01, 0x00, 0x00, 0x00, 0x06, 0x01, //
            0x03, 0x00, 0x00, 0x00, 0x0A,
          ]),
          timeout: const Duration(milliseconds: 100),
        ),
        throwsA(isA<TimeoutException>()),
      );

      await transport.disconnect();
      await server.close();
    });

    test('sendAndReceive throws when not connected', () async {
      final transport = TcpTransport();

      expect(
        () => transport.sendAndReceive(Uint8List.fromList([0x00])),
        throwsA(isA<StateError>()),
      );
    });

    test('multiple sequential requests', () async {
      final server = await ServerSocket.bind('127.0.0.1', 0);
      server.listen((client) {
        client.listen((data) => client.add(data));
      });

      final transport = TcpTransport();
      await transport.connect(
        TransportConfig(host: '127.0.0.1', port: server.port),
      );

      for (var i = 0; i < 5; i++) {
        final pdu = Uint8List.fromList([0x03, 0x00, i, 0x00, 0x01]);
        final request = ModbusTcpAdu.encode(
          transactionId: i,
          unitId: 1,
          pdu: pdu,
        );
        final response = await transport.sendAndReceive(request);
        expect(response, equals(request));
      }

      await transport.disconnect();
      await server.close();
    });
  });

  group('TcpServerTransport', () {
    test('start and stop', () async {
      final serverTransport = TcpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );
      expect(serverTransport.isListening, isTrue);
      expect(serverTransport.port, greaterThan(0));

      await serverTransport.stop();
      expect(serverTransport.isListening, isFalse);
    });

    test('accepts connections and receives data', () async {
      final serverTransport = TcpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );
      expect(serverTransport.isListening, isTrue);

      final actualPort = serverTransport.port;

      // Listen for incoming requests before connecting the client.
      final requestCompleter = Completer<(String, Uint8List)>();
      serverTransport.onRequest.listen((req) {
        if (!requestCompleter.isCompleted) {
          requestCompleter.complete(req);
        }
      });

      // Connect a client.
      final clientSocket = await Socket.connect('127.0.0.1', actualPort);

      // Send data from client.
      final testData = Uint8List.fromList([0x01, 0x02, 0x03]);
      clientSocket.add(testData);

      final (clientId, data) = await requestCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      expect(data, equals(testData));
      expect(clientId, isNotEmpty);

      clientSocket.destroy();
      await serverTransport.stop();
      expect(serverTransport.isListening, isFalse);
    });

    test('sendResponse delivers data back to client', () async {
      final serverTransport = TcpServerTransport();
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

      // Connect a client and set up response listener.
      final clientSocket = await Socket.connect('127.0.0.1', actualPort);
      final responseCompleter = Completer<List<int>>();
      clientSocket.listen((data) {
        if (!responseCompleter.isCompleted) {
          responseCompleter.complete(data);
        }
      });

      // Send data from client.
      clientSocket.add(Uint8List.fromList([0x01, 0x02, 0x03]));

      final responseData = await responseCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      expect(responseData, equals([0xFF, 0x01, 0x02, 0x03]));

      clientSocket.destroy();
      await serverTransport.stop();
    });

    test('handles multiple clients', () async {
      final serverTransport = TcpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );

      final actualPort = serverTransport.port;
      final receivedClientIds = <String>{};
      final allReceived = Completer<void>();

      serverTransport.onRequest.listen((req) {
        receivedClientIds.add(req.$1);
        if (receivedClientIds.length >= 2 && !allReceived.isCompleted) {
          allReceived.complete();
        }
      });

      // Connect two clients.
      final client1 = await Socket.connect('127.0.0.1', actualPort);
      final client2 = await Socket.connect('127.0.0.1', actualPort);

      client1.add(Uint8List.fromList([0x01]));
      client2.add(Uint8List.fromList([0x02]));

      await allReceived.future.timeout(const Duration(seconds: 2));
      expect(receivedClientIds.length, 2);

      client1.destroy();
      client2.destroy();
      await serverTransport.stop();
    });

    test('port getter throws when server not started', () {
      final serverTransport = TcpServerTransport();
      expect(() => serverTransport.port, throwsA(isA<StateError>()));
    });

    test('sendResponse throws for unknown clientId', () async {
      final serverTransport = TcpServerTransport();
      await serverTransport.start(
        const TransportConfig(host: '127.0.0.1', port: 0),
      );

      expect(
        () => serverTransport.sendResponse(
          'unknown:9999',
          Uint8List.fromList([0x01]),
        ),
        throwsA(isA<StateError>()),
      );

      await serverTransport.stop();
    });
  });
}
