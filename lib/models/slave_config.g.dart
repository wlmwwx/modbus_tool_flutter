// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slave_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SlaveConfigImpl _$$SlaveConfigImplFromJson(Map<String, dynamic> json) =>
    _$SlaveConfigImpl(
      id: json['id'] as String,
      slaveId: (json['slaveId'] as num?)?.toInt() ?? 1,
      coilCount: (json['coilCount'] as num?)?.toInt() ?? 10,
      discreteInputCount: (json['discreteInputCount'] as num?)?.toInt() ?? 10,
      inputRegisterCount: (json['inputRegisterCount'] as num?)?.toInt() ?? 10,
      holdingRegisterCount:
          (json['holdingRegisterCount'] as num?)?.toInt() ?? 10,
    );

Map<String, dynamic> _$$SlaveConfigImplToJson(_$SlaveConfigImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slaveId': instance.slaveId,
      'coilCount': instance.coilCount,
      'discreteInputCount': instance.discreteInputCount,
      'inputRegisterCount': instance.inputRegisterCount,
      'holdingRegisterCount': instance.holdingRegisterCount,
    };
