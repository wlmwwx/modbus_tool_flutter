// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'slave_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SlaveConfig _$SlaveConfigFromJson(Map<String, dynamic> json) {
  return _SlaveConfig.fromJson(json);
}

/// @nodoc
mixin _$SlaveConfig {
  String get id => throw _privateConstructorUsedError;
  int get slaveId => throw _privateConstructorUsedError;
  int get coilCount => throw _privateConstructorUsedError;
  int get discreteInputCount => throw _privateConstructorUsedError;
  int get inputRegisterCount => throw _privateConstructorUsedError;
  int get holdingRegisterCount => throw _privateConstructorUsedError;

  /// Serializes this SlaveConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SlaveConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SlaveConfigCopyWith<SlaveConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SlaveConfigCopyWith<$Res> {
  factory $SlaveConfigCopyWith(
    SlaveConfig value,
    $Res Function(SlaveConfig) then,
  ) = _$SlaveConfigCopyWithImpl<$Res, SlaveConfig>;
  @useResult
  $Res call({
    String id,
    int slaveId,
    int coilCount,
    int discreteInputCount,
    int inputRegisterCount,
    int holdingRegisterCount,
  });
}

/// @nodoc
class _$SlaveConfigCopyWithImpl<$Res, $Val extends SlaveConfig>
    implements $SlaveConfigCopyWith<$Res> {
  _$SlaveConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SlaveConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? slaveId = null,
    Object? coilCount = null,
    Object? discreteInputCount = null,
    Object? inputRegisterCount = null,
    Object? holdingRegisterCount = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            slaveId: null == slaveId
                ? _value.slaveId
                : slaveId // ignore: cast_nullable_to_non_nullable
                      as int,
            coilCount: null == coilCount
                ? _value.coilCount
                : coilCount // ignore: cast_nullable_to_non_nullable
                      as int,
            discreteInputCount: null == discreteInputCount
                ? _value.discreteInputCount
                : discreteInputCount // ignore: cast_nullable_to_non_nullable
                      as int,
            inputRegisterCount: null == inputRegisterCount
                ? _value.inputRegisterCount
                : inputRegisterCount // ignore: cast_nullable_to_non_nullable
                      as int,
            holdingRegisterCount: null == holdingRegisterCount
                ? _value.holdingRegisterCount
                : holdingRegisterCount // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SlaveConfigImplCopyWith<$Res>
    implements $SlaveConfigCopyWith<$Res> {
  factory _$$SlaveConfigImplCopyWith(
    _$SlaveConfigImpl value,
    $Res Function(_$SlaveConfigImpl) then,
  ) = __$$SlaveConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    int slaveId,
    int coilCount,
    int discreteInputCount,
    int inputRegisterCount,
    int holdingRegisterCount,
  });
}

/// @nodoc
class __$$SlaveConfigImplCopyWithImpl<$Res>
    extends _$SlaveConfigCopyWithImpl<$Res, _$SlaveConfigImpl>
    implements _$$SlaveConfigImplCopyWith<$Res> {
  __$$SlaveConfigImplCopyWithImpl(
    _$SlaveConfigImpl _value,
    $Res Function(_$SlaveConfigImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SlaveConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? slaveId = null,
    Object? coilCount = null,
    Object? discreteInputCount = null,
    Object? inputRegisterCount = null,
    Object? holdingRegisterCount = null,
  }) {
    return _then(
      _$SlaveConfigImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        slaveId: null == slaveId
            ? _value.slaveId
            : slaveId // ignore: cast_nullable_to_non_nullable
                  as int,
        coilCount: null == coilCount
            ? _value.coilCount
            : coilCount // ignore: cast_nullable_to_non_nullable
                  as int,
        discreteInputCount: null == discreteInputCount
            ? _value.discreteInputCount
            : discreteInputCount // ignore: cast_nullable_to_non_nullable
                  as int,
        inputRegisterCount: null == inputRegisterCount
            ? _value.inputRegisterCount
            : inputRegisterCount // ignore: cast_nullable_to_non_nullable
                  as int,
        holdingRegisterCount: null == holdingRegisterCount
            ? _value.holdingRegisterCount
            : holdingRegisterCount // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SlaveConfigImpl implements _SlaveConfig {
  const _$SlaveConfigImpl({
    required this.id,
    this.slaveId = 1,
    this.coilCount = 10,
    this.discreteInputCount = 10,
    this.inputRegisterCount = 10,
    this.holdingRegisterCount = 10,
  });

  factory _$SlaveConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$SlaveConfigImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey()
  final int slaveId;
  @override
  @JsonKey()
  final int coilCount;
  @override
  @JsonKey()
  final int discreteInputCount;
  @override
  @JsonKey()
  final int inputRegisterCount;
  @override
  @JsonKey()
  final int holdingRegisterCount;

  @override
  String toString() {
    return 'SlaveConfig(id: $id, slaveId: $slaveId, coilCount: $coilCount, discreteInputCount: $discreteInputCount, inputRegisterCount: $inputRegisterCount, holdingRegisterCount: $holdingRegisterCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SlaveConfigImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.slaveId, slaveId) || other.slaveId == slaveId) &&
            (identical(other.coilCount, coilCount) ||
                other.coilCount == coilCount) &&
            (identical(other.discreteInputCount, discreteInputCount) ||
                other.discreteInputCount == discreteInputCount) &&
            (identical(other.inputRegisterCount, inputRegisterCount) ||
                other.inputRegisterCount == inputRegisterCount) &&
            (identical(other.holdingRegisterCount, holdingRegisterCount) ||
                other.holdingRegisterCount == holdingRegisterCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    slaveId,
    coilCount,
    discreteInputCount,
    inputRegisterCount,
    holdingRegisterCount,
  );

  /// Create a copy of SlaveConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SlaveConfigImplCopyWith<_$SlaveConfigImpl> get copyWith =>
      __$$SlaveConfigImplCopyWithImpl<_$SlaveConfigImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SlaveConfigImplToJson(this);
  }
}

abstract class _SlaveConfig implements SlaveConfig {
  const factory _SlaveConfig({
    required final String id,
    final int slaveId,
    final int coilCount,
    final int discreteInputCount,
    final int inputRegisterCount,
    final int holdingRegisterCount,
  }) = _$SlaveConfigImpl;

  factory _SlaveConfig.fromJson(Map<String, dynamic> json) =
      _$SlaveConfigImpl.fromJson;

  @override
  String get id;
  @override
  int get slaveId;
  @override
  int get coilCount;
  @override
  int get discreteInputCount;
  @override
  int get inputRegisterCount;
  @override
  int get holdingRegisterCount;

  /// Create a copy of SlaveConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SlaveConfigImplCopyWith<_$SlaveConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
