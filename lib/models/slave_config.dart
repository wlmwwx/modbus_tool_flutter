import 'package:freezed_annotation/freezed_annotation.dart';

part 'slave_config.freezed.dart';
part 'slave_config.g.dart';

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
