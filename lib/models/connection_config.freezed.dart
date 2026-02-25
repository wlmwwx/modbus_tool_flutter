// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connection_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ConnectionConfig _$ConnectionConfigFromJson(Map<String, dynamic> json) {
  return _ConnectionConfig.fromJson(json);
}

/// @nodoc
mixin _$ConnectionConfig {
  ConnectionType get type => throw _privateConstructorUsedError;
  String get host => throw _privateConstructorUsedError;
  int get port => throw _privateConstructorUsedError;
  int get timeoutMs => throw _privateConstructorUsedError;
  bool get autoReconnect => throw _privateConstructorUsedError; // BLE specific
  String? get bleDeviceId => throw _privateConstructorUsedError;
  String? get bleDeviceName => throw _privateConstructorUsedError;
  String? get bleServiceUuid => throw _privateConstructorUsedError;
  String? get bleCharUuid => throw _privateConstructorUsedError;
  int get bleBaudRate => throw _privateConstructorUsedError;

  /// Serializes this ConnectionConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConnectionConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConnectionConfigCopyWith<ConnectionConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConnectionConfigCopyWith<$Res> {
  factory $ConnectionConfigCopyWith(
    ConnectionConfig value,
    $Res Function(ConnectionConfig) then,
  ) = _$ConnectionConfigCopyWithImpl<$Res, ConnectionConfig>;
  @useResult
  $Res call({
    ConnectionType type,
    String host,
    int port,
    int timeoutMs,
    bool autoReconnect,
    String? bleDeviceId,
    String? bleDeviceName,
    String? bleServiceUuid,
    String? bleCharUuid,
    int bleBaudRate,
  });
}

/// @nodoc
class _$ConnectionConfigCopyWithImpl<$Res, $Val extends ConnectionConfig>
    implements $ConnectionConfigCopyWith<$Res> {
  _$ConnectionConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConnectionConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? host = null,
    Object? port = null,
    Object? timeoutMs = null,
    Object? autoReconnect = null,
    Object? bleDeviceId = freezed,
    Object? bleDeviceName = freezed,
    Object? bleServiceUuid = freezed,
    Object? bleCharUuid = freezed,
    Object? bleBaudRate = null,
  }) {
    return _then(
      _value.copyWith(
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as ConnectionType,
            host: null == host
                ? _value.host
                : host // ignore: cast_nullable_to_non_nullable
                      as String,
            port: null == port
                ? _value.port
                : port // ignore: cast_nullable_to_non_nullable
                      as int,
            timeoutMs: null == timeoutMs
                ? _value.timeoutMs
                : timeoutMs // ignore: cast_nullable_to_non_nullable
                      as int,
            autoReconnect: null == autoReconnect
                ? _value.autoReconnect
                : autoReconnect // ignore: cast_nullable_to_non_nullable
                      as bool,
            bleDeviceId: freezed == bleDeviceId
                ? _value.bleDeviceId
                : bleDeviceId // ignore: cast_nullable_to_non_nullable
                      as String?,
            bleDeviceName: freezed == bleDeviceName
                ? _value.bleDeviceName
                : bleDeviceName // ignore: cast_nullable_to_non_nullable
                      as String?,
            bleServiceUuid: freezed == bleServiceUuid
                ? _value.bleServiceUuid
                : bleServiceUuid // ignore: cast_nullable_to_non_nullable
                      as String?,
            bleCharUuid: freezed == bleCharUuid
                ? _value.bleCharUuid
                : bleCharUuid // ignore: cast_nullable_to_non_nullable
                      as String?,
            bleBaudRate: null == bleBaudRate
                ? _value.bleBaudRate
                : bleBaudRate // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ConnectionConfigImplCopyWith<$Res>
    implements $ConnectionConfigCopyWith<$Res> {
  factory _$$ConnectionConfigImplCopyWith(
    _$ConnectionConfigImpl value,
    $Res Function(_$ConnectionConfigImpl) then,
  ) = __$$ConnectionConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    ConnectionType type,
    String host,
    int port,
    int timeoutMs,
    bool autoReconnect,
    String? bleDeviceId,
    String? bleDeviceName,
    String? bleServiceUuid,
    String? bleCharUuid,
    int bleBaudRate,
  });
}

/// @nodoc
class __$$ConnectionConfigImplCopyWithImpl<$Res>
    extends _$ConnectionConfigCopyWithImpl<$Res, _$ConnectionConfigImpl>
    implements _$$ConnectionConfigImplCopyWith<$Res> {
  __$$ConnectionConfigImplCopyWithImpl(
    _$ConnectionConfigImpl _value,
    $Res Function(_$ConnectionConfigImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ConnectionConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? host = null,
    Object? port = null,
    Object? timeoutMs = null,
    Object? autoReconnect = null,
    Object? bleDeviceId = freezed,
    Object? bleDeviceName = freezed,
    Object? bleServiceUuid = freezed,
    Object? bleCharUuid = freezed,
    Object? bleBaudRate = null,
  }) {
    return _then(
      _$ConnectionConfigImpl(
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as ConnectionType,
        host: null == host
            ? _value.host
            : host // ignore: cast_nullable_to_non_nullable
                  as String,
        port: null == port
            ? _value.port
            : port // ignore: cast_nullable_to_non_nullable
                  as int,
        timeoutMs: null == timeoutMs
            ? _value.timeoutMs
            : timeoutMs // ignore: cast_nullable_to_non_nullable
                  as int,
        autoReconnect: null == autoReconnect
            ? _value.autoReconnect
            : autoReconnect // ignore: cast_nullable_to_non_nullable
                  as bool,
        bleDeviceId: freezed == bleDeviceId
            ? _value.bleDeviceId
            : bleDeviceId // ignore: cast_nullable_to_non_nullable
                  as String?,
        bleDeviceName: freezed == bleDeviceName
            ? _value.bleDeviceName
            : bleDeviceName // ignore: cast_nullable_to_non_nullable
                  as String?,
        bleServiceUuid: freezed == bleServiceUuid
            ? _value.bleServiceUuid
            : bleServiceUuid // ignore: cast_nullable_to_non_nullable
                  as String?,
        bleCharUuid: freezed == bleCharUuid
            ? _value.bleCharUuid
            : bleCharUuid // ignore: cast_nullable_to_non_nullable
                  as String?,
        bleBaudRate: null == bleBaudRate
            ? _value.bleBaudRate
            : bleBaudRate // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ConnectionConfigImpl implements _ConnectionConfig {
  const _$ConnectionConfigImpl({
    required this.type,
    this.host = '192.168.1.1',
    this.port = 502,
    this.timeoutMs = 1000,
    this.autoReconnect = true,
    this.bleDeviceId,
    this.bleDeviceName,
    this.bleServiceUuid,
    this.bleCharUuid,
    this.bleBaudRate = 9600,
  });

  factory _$ConnectionConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConnectionConfigImplFromJson(json);

  @override
  final ConnectionType type;
  @override
  @JsonKey()
  final String host;
  @override
  @JsonKey()
  final int port;
  @override
  @JsonKey()
  final int timeoutMs;
  @override
  @JsonKey()
  final bool autoReconnect;
  // BLE specific
  @override
  final String? bleDeviceId;
  @override
  final String? bleDeviceName;
  @override
  final String? bleServiceUuid;
  @override
  final String? bleCharUuid;
  @override
  @JsonKey()
  final int bleBaudRate;

  @override
  String toString() {
    return 'ConnectionConfig(type: $type, host: $host, port: $port, timeoutMs: $timeoutMs, autoReconnect: $autoReconnect, bleDeviceId: $bleDeviceId, bleDeviceName: $bleDeviceName, bleServiceUuid: $bleServiceUuid, bleCharUuid: $bleCharUuid, bleBaudRate: $bleBaudRate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConnectionConfigImpl &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.host, host) || other.host == host) &&
            (identical(other.port, port) || other.port == port) &&
            (identical(other.timeoutMs, timeoutMs) ||
                other.timeoutMs == timeoutMs) &&
            (identical(other.autoReconnect, autoReconnect) ||
                other.autoReconnect == autoReconnect) &&
            (identical(other.bleDeviceId, bleDeviceId) ||
                other.bleDeviceId == bleDeviceId) &&
            (identical(other.bleDeviceName, bleDeviceName) ||
                other.bleDeviceName == bleDeviceName) &&
            (identical(other.bleServiceUuid, bleServiceUuid) ||
                other.bleServiceUuid == bleServiceUuid) &&
            (identical(other.bleCharUuid, bleCharUuid) ||
                other.bleCharUuid == bleCharUuid) &&
            (identical(other.bleBaudRate, bleBaudRate) ||
                other.bleBaudRate == bleBaudRate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    type,
    host,
    port,
    timeoutMs,
    autoReconnect,
    bleDeviceId,
    bleDeviceName,
    bleServiceUuid,
    bleCharUuid,
    bleBaudRate,
  );

  /// Create a copy of ConnectionConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConnectionConfigImplCopyWith<_$ConnectionConfigImpl> get copyWith =>
      __$$ConnectionConfigImplCopyWithImpl<_$ConnectionConfigImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ConnectionConfigImplToJson(this);
  }
}

abstract class _ConnectionConfig implements ConnectionConfig {
  const factory _ConnectionConfig({
    required final ConnectionType type,
    final String host,
    final int port,
    final int timeoutMs,
    final bool autoReconnect,
    final String? bleDeviceId,
    final String? bleDeviceName,
    final String? bleServiceUuid,
    final String? bleCharUuid,
    final int bleBaudRate,
  }) = _$ConnectionConfigImpl;

  factory _ConnectionConfig.fromJson(Map<String, dynamic> json) =
      _$ConnectionConfigImpl.fromJson;

  @override
  ConnectionType get type;
  @override
  String get host;
  @override
  int get port;
  @override
  int get timeoutMs;
  @override
  bool get autoReconnect; // BLE specific
  @override
  String? get bleDeviceId;
  @override
  String? get bleDeviceName;
  @override
  String? get bleServiceUuid;
  @override
  String? get bleCharUuid;
  @override
  int get bleBaudRate;

  /// Create a copy of ConnectionConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConnectionConfigImplCopyWith<_$ConnectionConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
