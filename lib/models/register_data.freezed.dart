// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'register_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

RegisterValue _$RegisterValueFromJson(Map<String, dynamic> json) {
  return _RegisterValue.fromJson(json);
}

/// @nodoc
mixin _$RegisterValue {
  int get address => throw _privateConstructorUsedError;
  int get rawValue => throw _privateConstructorUsedError;
  String get alias => throw _privateConstructorUsedError;
  DataFormat get format => throw _privateConstructorUsedError;

  /// Serializes this RegisterValue to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RegisterValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RegisterValueCopyWith<RegisterValue> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RegisterValueCopyWith<$Res> {
  factory $RegisterValueCopyWith(
    RegisterValue value,
    $Res Function(RegisterValue) then,
  ) = _$RegisterValueCopyWithImpl<$Res, RegisterValue>;
  @useResult
  $Res call({int address, int rawValue, String alias, DataFormat format});
}

/// @nodoc
class _$RegisterValueCopyWithImpl<$Res, $Val extends RegisterValue>
    implements $RegisterValueCopyWith<$Res> {
  _$RegisterValueCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RegisterValue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? address = null,
    Object? rawValue = null,
    Object? alias = null,
    Object? format = null,
  }) {
    return _then(
      _value.copyWith(
            address: null == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as int,
            rawValue: null == rawValue
                ? _value.rawValue
                : rawValue // ignore: cast_nullable_to_non_nullable
                      as int,
            alias: null == alias
                ? _value.alias
                : alias // ignore: cast_nullable_to_non_nullable
                      as String,
            format: null == format
                ? _value.format
                : format // ignore: cast_nullable_to_non_nullable
                      as DataFormat,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RegisterValueImplCopyWith<$Res>
    implements $RegisterValueCopyWith<$Res> {
  factory _$$RegisterValueImplCopyWith(
    _$RegisterValueImpl value,
    $Res Function(_$RegisterValueImpl) then,
  ) = __$$RegisterValueImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int address, int rawValue, String alias, DataFormat format});
}

/// @nodoc
class __$$RegisterValueImplCopyWithImpl<$Res>
    extends _$RegisterValueCopyWithImpl<$Res, _$RegisterValueImpl>
    implements _$$RegisterValueImplCopyWith<$Res> {
  __$$RegisterValueImplCopyWithImpl(
    _$RegisterValueImpl _value,
    $Res Function(_$RegisterValueImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RegisterValue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? address = null,
    Object? rawValue = null,
    Object? alias = null,
    Object? format = null,
  }) {
    return _then(
      _$RegisterValueImpl(
        address: null == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as int,
        rawValue: null == rawValue
            ? _value.rawValue
            : rawValue // ignore: cast_nullable_to_non_nullable
                  as int,
        alias: null == alias
            ? _value.alias
            : alias // ignore: cast_nullable_to_non_nullable
                  as String,
        format: null == format
            ? _value.format
            : format // ignore: cast_nullable_to_non_nullable
                  as DataFormat,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$RegisterValueImpl implements _RegisterValue {
  const _$RegisterValueImpl({
    required this.address,
    required this.rawValue,
    this.alias = '',
    this.format = DataFormat.unsigned16,
  });

  factory _$RegisterValueImpl.fromJson(Map<String, dynamic> json) =>
      _$$RegisterValueImplFromJson(json);

  @override
  final int address;
  @override
  final int rawValue;
  @override
  @JsonKey()
  final String alias;
  @override
  @JsonKey()
  final DataFormat format;

  @override
  String toString() {
    return 'RegisterValue(address: $address, rawValue: $rawValue, alias: $alias, format: $format)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegisterValueImpl &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.rawValue, rawValue) ||
                other.rawValue == rawValue) &&
            (identical(other.alias, alias) || other.alias == alias) &&
            (identical(other.format, format) || other.format == format));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, address, rawValue, alias, format);

  /// Create a copy of RegisterValue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RegisterValueImplCopyWith<_$RegisterValueImpl> get copyWith =>
      __$$RegisterValueImplCopyWithImpl<_$RegisterValueImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RegisterValueImplToJson(this);
  }
}

abstract class _RegisterValue implements RegisterValue {
  const factory _RegisterValue({
    required final int address,
    required final int rawValue,
    final String alias,
    final DataFormat format,
  }) = _$RegisterValueImpl;

  factory _RegisterValue.fromJson(Map<String, dynamic> json) =
      _$RegisterValueImpl.fromJson;

  @override
  int get address;
  @override
  int get rawValue;
  @override
  String get alias;
  @override
  DataFormat get format;

  /// Create a copy of RegisterValue
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RegisterValueImplCopyWith<_$RegisterValueImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
