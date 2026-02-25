import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_data.freezed.dart';
part 'register_data.g.dart';

enum DataFormat {
  signed16,
  unsigned16,
  signed32be,
  signed32le,
  unsigned32be,
  unsigned32le,
  float32be,
  float32le,
  hex,
  binary,
  ascii,
}

enum DataArea {
  coils,
  discreteInputs,
  inputRegisters,
  holdingRegisters,
}

@freezed
class RegisterValue with _$RegisterValue {
  const factory RegisterValue({
    required int address,
    required int rawValue,
    @Default('') String alias,
    @Default(DataFormat.unsigned16) DataFormat format,
  }) = _RegisterValue;

  factory RegisterValue.fromJson(Map<String, dynamic> json) =>
      _$RegisterValueFromJson(json);
}
