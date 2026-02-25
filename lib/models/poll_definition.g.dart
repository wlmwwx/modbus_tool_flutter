// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poll_definition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PollDefinitionImpl _$$PollDefinitionImplFromJson(Map<String, dynamic> json) =>
    _$PollDefinitionImpl(
      id: json['id'] as String,
      slaveId: (json['slaveId'] as num?)?.toInt() ?? 1,
      functionCode: (json['functionCode'] as num?)?.toInt() ?? 3,
      startAddress: (json['startAddress'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 10,
      pollIntervalMs: (json['pollIntervalMs'] as num?)?.toInt() ?? 1000,
      name: json['name'] as String? ?? '',
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$PollDefinitionImplToJson(
  _$PollDefinitionImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'slaveId': instance.slaveId,
  'functionCode': instance.functionCode,
  'startAddress': instance.startAddress,
  'quantity': instance.quantity,
  'pollIntervalMs': instance.pollIntervalMs,
  'name': instance.name,
  'aliases': instance.aliases,
};
