import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/connection_config.dart';
import '../models/slave_config.dart';
import '../models/register_data.dart';
import '../models/log_entry.dart';
import '../services/modbus_slave.dart';
import '../transport/modbus_transport.dart';
import '../transport/tcp_transport.dart';
import '../transport/udp_transport.dart';
import '../utils/adu_type_helper.dart';
import 'log_provider.dart';

class SlaveState {
  final List<SlaveConfig> configs;
  final Map<String, Map<DataArea, List<RegisterValue>>>
      registerData; // configId -> area -> values
  final bool isListening;
  final int requestCount;
  final int errorCount;
  final int activeConfigIndex;
  final DataArea activeDataArea;

  /// Slave's own server connection settings (independent of Poll).
  final ConnectionType serverType;
  final String serverHost;
  final int serverPort;

  const SlaveState({
    this.configs = const [],
    this.registerData = const {},
    this.isListening = false,
    this.requestCount = 0,
    this.errorCount = 0,
    this.activeConfigIndex = 0,
    this.activeDataArea = DataArea.holdingRegisters,
    this.serverType = ConnectionType.tcp,
    this.serverHost = '0.0.0.0',
    this.serverPort = 502,
  });

  SlaveState copyWith({
    List<SlaveConfig>? configs,
    Map<String, Map<DataArea, List<RegisterValue>>>? registerData,
    bool? isListening,
    int? requestCount,
    int? errorCount,
    int? activeConfigIndex,
    DataArea? activeDataArea,
    ConnectionType? serverType,
    String? serverHost,
    int? serverPort,
  }) {
    return SlaveState(
      configs: configs ?? this.configs,
      registerData: registerData ?? this.registerData,
      isListening: isListening ?? this.isListening,
      requestCount: requestCount ?? this.requestCount,
      errorCount: errorCount ?? this.errorCount,
      activeConfigIndex: activeConfigIndex ?? this.activeConfigIndex,
      activeDataArea: activeDataArea ?? this.activeDataArea,
      serverType: serverType ?? this.serverType,
      serverHost: serverHost ?? this.serverHost,
      serverPort: serverPort ?? this.serverPort,
    );
  }
}

class SlaveNotifier extends StateNotifier<SlaveState> {
  final Ref _ref;
  final Map<int, ModbusSlave> _slaves = {};
  SlaveServer? _server;
  ModbusServerTransport? _serverTransport;

  SlaveNotifier(this._ref) : super(const SlaveState());

  /// Update the server connection type.
  void setServerType(ConnectionType type) {
    state = state.copyWith(serverType: type);
  }

  /// Update the server listen host.
  void setServerHost(String host) {
    state = state.copyWith(serverHost: host);
  }

  /// Update the server listen port.
  void setServerPort(int port) {
    state = state.copyWith(serverPort: port);
  }

  /// Add a new slave config and create the corresponding ModbusSlave.
  void addConfig(SlaveConfig config) {
    final slave = ModbusSlave(
      slaveId: config.slaveId,
      coilCount: config.coilCount,
      discreteInputCount: config.discreteInputCount,
      inputRegisterCount: config.inputRegisterCount,
      holdingRegisterCount: config.holdingRegisterCount,
    );

    // Wire callbacks to refresh register data on writes from master.
    slave.onHoldingRegistersWritten = (address, values) {
      _refreshRegisterData(config.id);
    };
    slave.onCoilsWritten = (address, values) {
      _refreshRegisterData(config.id);
    };

    _slaves[config.slaveId] = slave;

    final areaData = _buildRegisterData(config, slave);

    state = state.copyWith(
      configs: [...state.configs, config],
      registerData: {...state.registerData, config.id: areaData},
    );
  }

  /// Remove a slave config and its ModbusSlave.
  void removeConfig(String configId) {
    final config = state.configs.firstWhere((c) => c.id == configId);
    _slaves.remove(config.slaveId);

    state = state.copyWith(
      configs: state.configs.where((c) => c.id != configId).toList(),
      registerData:
          Map<String, Map<DataArea, List<RegisterValue>>>.from(
              state.registerData)
            ..remove(configId),
    );
  }

  /// Start listening using the Slave's own server config.
  Future<void> startListening() async {
    final aduType = aduTypeFromConnectionType(state.serverType);

    _serverTransport = _createServerTransport(state.serverType);

    final transportConfig = TransportConfig(
      host: state.serverHost,
      port: state.serverPort,
    );

    _server = SlaveServer(
      slaves: _slaves,
      serverTransport: _serverTransport!,
      aduType: aduType,
    );

    _server!.onLog = (LogEntry entry) {
      _ref.read(logProvider.notifier).addEntry(entry);
    };

    await _server!.start(transportConfig);

    state = state.copyWith(isListening: true);
  }

  /// Subscribe to an already-started server transport (no new start call).
  void startProcessing({
    required ModbusServerTransport serverTransport,
    AduType aduType = AduType.tcp,
  }) {
    _serverTransport = serverTransport;
    _server = SlaveServer(
      slaves: _slaves,
      serverTransport: serverTransport,
      aduType: aduType,
    );

    _server!.onLog = (LogEntry entry) {
      _ref.read(logProvider.notifier).addEntry(entry);
    };

    _server!.startProcessing();

    state = state.copyWith(isListening: true);
  }

  /// Stop the SlaveServer and its transport.
  Future<void> stopListening() async {
    await _server?.stop();
    _server = null;
    _serverTransport = null;

    state = state.copyWith(
      isListening: false,
      requestCount: 0,
      errorCount: 0,
    );
  }

  /// Set a single register value from the UI.
  void setRegisterValue({
    required String configId,
    required DataArea area,
    required int address,
    required int value,
  }) {
    final config = state.configs.firstWhere((c) => c.id == configId);
    final slave = _slaves[config.slaveId];
    if (slave == null) return;

    switch (area) {
      case DataArea.coils:
        slave.setCoil(address, value != 0);
        break;
      case DataArea.discreteInputs:
        slave.setDiscreteInput(address, value != 0);
        break;
      case DataArea.inputRegisters:
        slave.setInputRegister(address, value);
        break;
      case DataArea.holdingRegisters:
        slave.setHoldingRegister(address, value);
        break;
    }

    _refreshRegisterData(configId);
  }

  /// Set which config tab is active.
  void setActiveConfig(int index) {
    state = state.copyWith(activeConfigIndex: index);
  }

  /// Set which data area tab is active.
  void setActiveDataArea(DataArea area) {
    state = state.copyWith(activeDataArea: area);
  }

  /// Refresh register data from the slave's internal state.
  void _refreshRegisterData(String configId) {
    final config = state.configs.firstWhere((c) => c.id == configId);
    final slave = _slaves[config.slaveId];
    if (slave == null) return;

    final areaData = _buildRegisterData(config, slave);

    // Update stats from server.
    final reqCount = _server?.requestCount ?? state.requestCount;
    final errCount = _server?.errorCount ?? state.errorCount;

    state = state.copyWith(
      registerData: {...state.registerData, configId: areaData},
      requestCount: reqCount,
      errorCount: errCount,
    );
  }

  /// Build the full register data map for a config from the slave.
  Map<DataArea, List<RegisterValue>> _buildRegisterData(
      SlaveConfig config, ModbusSlave slave) {
    // Preserve existing aliases/formats if present.
    final existing = state.registerData[config.id];

    return {
      DataArea.coils: List<RegisterValue>.generate(config.coilCount, (i) {
        final prev = existing?[DataArea.coils];
        return RegisterValue(
          address: i,
          rawValue: slave.getCoil(i) ? 1 : 0,
          alias: (prev != null && i < prev.length) ? prev[i].alias : '',
          format: (prev != null && i < prev.length)
              ? prev[i].format
              : DataFormat.unsigned16,
        );
      }),
      DataArea.discreteInputs:
          List<RegisterValue>.generate(config.discreteInputCount, (i) {
        final prev = existing?[DataArea.discreteInputs];
        return RegisterValue(
          address: i,
          rawValue: slave.getDiscreteInput(i) ? 1 : 0,
          alias: (prev != null && i < prev.length) ? prev[i].alias : '',
          format: (prev != null && i < prev.length)
              ? prev[i].format
              : DataFormat.unsigned16,
        );
      }),
      DataArea.inputRegisters:
          List<RegisterValue>.generate(config.inputRegisterCount, (i) {
        final prev = existing?[DataArea.inputRegisters];
        return RegisterValue(
          address: i,
          rawValue: slave.getInputRegister(i),
          alias: (prev != null && i < prev.length) ? prev[i].alias : '',
          format: (prev != null && i < prev.length)
              ? prev[i].format
              : DataFormat.unsigned16,
        );
      }),
      DataArea.holdingRegisters:
          List<RegisterValue>.generate(config.holdingRegisterCount, (i) {
        final prev = existing?[DataArea.holdingRegisters];
        return RegisterValue(
          address: i,
          rawValue: slave.getHoldingRegister(i),
          alias: (prev != null && i < prev.length) ? prev[i].alias : '',
          format: (prev != null && i < prev.length)
              ? prev[i].format
              : DataFormat.unsigned16,
        );
      }),
    };
  }

  /// Update alias for a register in a specific config and area.
  void updateAlias(
      String configId, DataArea area, int registerIndex, String alias) {
    final configData = state.registerData[configId];
    if (configData == null) return;
    final areaData = configData[area];
    if (areaData == null || registerIndex >= areaData.length) return;

    final updated = List<RegisterValue>.from(areaData);
    updated[registerIndex] = updated[registerIndex].copyWith(alias: alias);

    state = state.copyWith(
      registerData: {
        ...state.registerData,
        configId: {...configData, area: updated},
      },
    );
  }

  /// Update display format for a register.
  void updateFormat(
      String configId, DataArea area, int registerIndex, DataFormat format) {
    final configData = state.registerData[configId];
    if (configData == null) return;
    final areaData = configData[area];
    if (areaData == null || registerIndex >= areaData.length) return;

    final updated = List<RegisterValue>.from(areaData);
    updated[registerIndex] = updated[registerIndex].copyWith(format: format);

    state = state.copyWith(
      registerData: {
        ...state.registerData,
        configId: {...configData, area: updated},
      },
    );
  }

  ModbusServerTransport _createServerTransport(ConnectionType type) {
    switch (type) {
      case ConnectionType.tcp:
        return TcpServerTransport();
      case ConnectionType.udp:
        return UdpServerTransport();
      case ConnectionType.rtuOverTcp:
        return TcpServerTransport(); // RTU framing handled by SlaveServer
      case ConnectionType.rtuOverUdp:
        return UdpServerTransport();
      case ConnectionType.ble:
        throw UnsupportedError('BLE Slave mode not supported');
    }
  }

  @override
  void dispose() {
    _server?.stop();
    super.dispose();
  }
}

final slaveProvider =
    StateNotifierProvider<SlaveNotifier, SlaveState>((ref) {
  return SlaveNotifier(ref);
});
