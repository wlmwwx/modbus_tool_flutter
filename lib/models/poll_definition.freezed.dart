// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poll_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

PollDefinition _$PollDefinitionFromJson(Map<String, dynamic> json) {
  return _PollDefinition.fromJson(json);
}

/// @nodoc
mixin _$PollDefinition {
  String get id => throw _privateConstructorUsedError;
  int get slaveId => throw _privateConstructorUsedError;
  int get functionCode => throw _privateConstructorUsedError;
  int get startAddress => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  int get pollIntervalMs => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  List<String> get aliases => throw _privateConstructorUsedError;

  /// Serializes this PollDefinition to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PollDefinition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PollDefinitionCopyWith<PollDefinition> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PollDefinitionCopyWith<$Res> {
  factory $PollDefinitionCopyWith(
    PollDefinition value,
    $Res Function(PollDefinition) then,
  ) = _$PollDefinitionCopyWithImpl<$Res, PollDefinition>;
  @useResult
  $Res call({
    String id,
    int slaveId,
    int functionCode,
    int startAddress,
    int quantity,
    int pollIntervalMs,
    String name,
    List<String> aliases,
  });
}

/// @nodoc
class _$PollDefinitionCopyWithImpl<$Res, $Val extends PollDefinition>
    implements $PollDefinitionCopyWith<$Res> {
  _$PollDefinitionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PollDefinition
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? slaveId = null,
    Object? functionCode = null,
    Object? startAddress = null,
    Object? quantity = null,
    Object? pollIntervalMs = null,
    Object? name = null,
    Object? aliases = null,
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
            functionCode: null == functionCode
                ? _value.functionCode
                : functionCode // ignore: cast_nullable_to_non_nullable
                      as int,
            startAddress: null == startAddress
                ? _value.startAddress
                : startAddress // ignore: cast_nullable_to_non_nullable
                      as int,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as int,
            pollIntervalMs: null == pollIntervalMs
                ? _value.pollIntervalMs
                : pollIntervalMs // ignore: cast_nullable_to_non_nullable
                      as int,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            aliases: null == aliases
                ? _value.aliases
                : aliases // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PollDefinitionImplCopyWith<$Res>
    implements $PollDefinitionCopyWith<$Res> {
  factory _$$PollDefinitionImplCopyWith(
    _$PollDefinitionImpl value,
    $Res Function(_$PollDefinitionImpl) then,
  ) = __$$PollDefinitionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    int slaveId,
    int functionCode,
    int startAddress,
    int quantity,
    int pollIntervalMs,
    String name,
    List<String> aliases,
  });
}

/// @nodoc
class __$$PollDefinitionImplCopyWithImpl<$Res>
    extends _$PollDefinitionCopyWithImpl<$Res, _$PollDefinitionImpl>
    implements _$$PollDefinitionImplCopyWith<$Res> {
  __$$PollDefinitionImplCopyWithImpl(
    _$PollDefinitionImpl _value,
    $Res Function(_$PollDefinitionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PollDefinition
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? slaveId = null,
    Object? functionCode = null,
    Object? startAddress = null,
    Object? quantity = null,
    Object? pollIntervalMs = null,
    Object? name = null,
    Object? aliases = null,
  }) {
    return _then(
      _$PollDefinitionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        slaveId: null == slaveId
            ? _value.slaveId
            : slaveId // ignore: cast_nullable_to_non_nullable
                  as int,
        functionCode: null == functionCode
            ? _value.functionCode
            : functionCode // ignore: cast_nullable_to_non_nullable
                  as int,
        startAddress: null == startAddress
            ? _value.startAddress
            : startAddress // ignore: cast_nullable_to_non_nullable
                  as int,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as int,
        pollIntervalMs: null == pollIntervalMs
            ? _value.pollIntervalMs
            : pollIntervalMs // ignore: cast_nullable_to_non_nullable
                  as int,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        aliases: null == aliases
            ? _value._aliases
            : aliases // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PollDefinitionImpl implements _PollDefinition {
  const _$PollDefinitionImpl({
    required this.id,
    this.slaveId = 1,
    this.functionCode = 3,
    this.startAddress = 0,
    this.quantity = 10,
    this.pollIntervalMs = 1000,
    this.name = '',
    final List<String> aliases = const [],
  }) : _aliases = aliases;

  factory _$PollDefinitionImpl.fromJson(Map<String, dynamic> json) =>
      _$$PollDefinitionImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey()
  final int slaveId;
  @override
  @JsonKey()
  final int functionCode;
  @override
  @JsonKey()
  final int startAddress;
  @override
  @JsonKey()
  final int quantity;
  @override
  @JsonKey()
  final int pollIntervalMs;
  @override
  @JsonKey()
  final String name;
  final List<String> _aliases;
  @override
  @JsonKey()
  List<String> get aliases {
    if (_aliases is EqualUnmodifiableListView) return _aliases;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_aliases);
  }

  @override
  String toString() {
    return 'PollDefinition(id: $id, slaveId: $slaveId, functionCode: $functionCode, startAddress: $startAddress, quantity: $quantity, pollIntervalMs: $pollIntervalMs, name: $name, aliases: $aliases)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PollDefinitionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.slaveId, slaveId) || other.slaveId == slaveId) &&
            (identical(other.functionCode, functionCode) ||
                other.functionCode == functionCode) &&
            (identical(other.startAddress, startAddress) ||
                other.startAddress == startAddress) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.pollIntervalMs, pollIntervalMs) ||
                other.pollIntervalMs == pollIntervalMs) &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality().equals(other._aliases, _aliases));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    slaveId,
    functionCode,
    startAddress,
    quantity,
    pollIntervalMs,
    name,
    const DeepCollectionEquality().hash(_aliases),
  );

  /// Create a copy of PollDefinition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PollDefinitionImplCopyWith<_$PollDefinitionImpl> get copyWith =>
      __$$PollDefinitionImplCopyWithImpl<_$PollDefinitionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PollDefinitionImplToJson(this);
  }
}

abstract class _PollDefinition implements PollDefinition {
  const factory _PollDefinition({
    required final String id,
    final int slaveId,
    final int functionCode,
    final int startAddress,
    final int quantity,
    final int pollIntervalMs,
    final String name,
    final List<String> aliases,
  }) = _$PollDefinitionImpl;

  factory _PollDefinition.fromJson(Map<String, dynamic> json) =
      _$PollDefinitionImpl.fromJson;

  @override
  String get id;
  @override
  int get slaveId;
  @override
  int get functionCode;
  @override
  int get startAddress;
  @override
  int get quantity;
  @override
  int get pollIntervalMs;
  @override
  String get name;
  @override
  List<String> get aliases;

  /// Create a copy of PollDefinition
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PollDefinitionImplCopyWith<_$PollDefinitionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
