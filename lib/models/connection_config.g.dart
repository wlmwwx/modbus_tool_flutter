// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ConnectionConfigImpl _$$ConnectionConfigImplFromJson(
  Map<String, dynamic> json,
) => _$ConnectionConfigImpl(
  type: $enumDecode(_$ConnectionTypeEnumMap, json['type']),
  host: json['host'] as String? ?? '192.168.1.1',
  port: (json['port'] as num?)?.toInt() ?? 502,
  timeoutMs: (json['timeoutMs'] as num?)?.toInt() ?? 1000,
  autoReconnect: json['autoReconnect'] as bool? ?? true,
  bleDeviceId: json['bleDeviceId'] as String?,
  bleDeviceName: json['bleDeviceName'] as String?,
  bleServiceUuid: json['bleServiceUuid'] as String?,
  bleCharUuid: json['bleCharUuid'] as String?,
  bleBaudRate: (json['bleBaudRate'] as num?)?.toInt() ?? 9600,
);

Map<String, dynamic> _$$ConnectionConfigImplToJson(
  _$ConnectionConfigImpl instance,
) => <String, dynamic>{
  'type': _$ConnectionTypeEnumMap[instance.type]!,
  'host': instance.host,
  'port': instance.port,
  'timeoutMs': instance.timeoutMs,
  'autoReconnect': instance.autoReconnect,
  'bleDeviceId': instance.bleDeviceId,
  'bleDeviceName': instance.bleDeviceName,
  'bleServiceUuid': instance.bleServiceUuid,
  'bleCharUuid': instance.bleCharUuid,
  'bleBaudRate': instance.bleBaudRate,
};

const _$ConnectionTypeEnumMap = {
  ConnectionType.tcp: 'tcp',
  ConnectionType.udp: 'udp',
  ConnectionType.rtuOverTcp: 'rtuOverTcp',
  ConnectionType.rtuOverUdp: 'rtuOverUdp',
  ConnectionType.ble: 'ble',
};
