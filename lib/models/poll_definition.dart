import 'package:freezed_annotation/freezed_annotation.dart';

part 'poll_definition.freezed.dart';
part 'poll_definition.g.dart';

@freezed
class PollDefinition with _$PollDefinition {
  const factory PollDefinition({
    required String id,
    @Default(1) int slaveId,
    @Default(3) int functionCode,
    @Default(0) int startAddress,
    @Default(10) int quantity,
    @Default(1000) int pollIntervalMs,
    @Default('') String name,
    @Default([]) List<String> aliases,
  }) = _PollDefinition;

  factory PollDefinition.fromJson(Map<String, dynamic> json) =>
      _$PollDefinitionFromJson(json);
}
