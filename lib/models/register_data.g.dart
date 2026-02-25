// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RegisterValueImpl _$$RegisterValueImplFromJson(Map<String, dynamic> json) =>
    _$RegisterValueImpl(
      address: (json['address'] as num).toInt(),
      rawValue: (json['rawValue'] as num).toInt(),
      alias: json['alias'] as String? ?? '',
      format:
          $enumDecodeNullable(_$DataFormatEnumMap, json['format']) ??
          DataFormat.unsigned16,
    );

Map<String, dynamic> _$$RegisterValueImplToJson(_$RegisterValueImpl instance) =>
    <String, dynamic>{
      'address': instance.address,
      'rawValue': instance.rawValue,
      'alias': instance.alias,
      'format': _$DataFormatEnumMap[instance.format]!,
    };

const _$DataFormatEnumMap = {
  DataFormat.signed16: 'signed16',
  DataFormat.unsigned16: 'unsigned16',
  DataFormat.signed32be: 'signed32be',
  DataFormat.signed32le: 'signed32le',
  DataFormat.unsigned32be: 'unsigned32be',
  DataFormat.unsigned32le: 'unsigned32le',
  DataFormat.float32be: 'float32be',
  DataFormat.float32le: 'float32le',
  DataFormat.hex: 'hex',
  DataFormat.binary: 'binary',
  DataFormat.ascii: 'ascii',
};
