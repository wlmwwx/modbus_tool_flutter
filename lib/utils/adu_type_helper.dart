import '../models/connection_config.dart';
import '../transport/modbus_transport.dart';

/// Convert a [ConnectionType] to the corresponding [AduType].
AduType aduTypeFromConnectionType(ConnectionType? type) {
  switch (type) {
    case ConnectionType.rtuOverTcp:
    case ConnectionType.rtuOverUdp:
    case ConnectionType.ble:
      return AduType.rtu;
    default:
      return AduType.tcp;
  }
}
