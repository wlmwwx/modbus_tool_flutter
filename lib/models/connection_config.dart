import 'package:freezed_annotation/freezed_annotation.dart';

part 'connection_config.freezed.dart';
part 'connection_config.g.dart';

enum ConnectionType { tcp, udp, rtuOverTcp, rtuOverUdp, ble }
enum ModbusMode { master, slave }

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
    String? bleDeviceName,
    String? bleServiceUuid,
    String? bleCharUuid,
    @Default(9600) int bleBaudRate,
  }) = _ConnectionConfig;

  factory ConnectionConfig.fromJson(Map<String, dynamic> json) =>
      _$ConnectionConfigFromJson(json);
}
