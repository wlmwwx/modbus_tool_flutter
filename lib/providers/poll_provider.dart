import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/poll_definition.dart';
import '../models/register_data.dart';
import '../models/log_entry.dart';
import '../services/modbus_master.dart';
import 'chart_provider.dart';
import 'log_provider.dart';

class PollState {
  final List<PollDefinition> definitions;
  final Map<String, List<RegisterValue>> registerData; // defId -> values
  final Map<String, bool> isPolling; // defId -> polling active
  final Map<String, int> txCount; // defId -> successful polls
  final Map<String, int> errCount; // defId -> errors
  final int activeDefinitionIndex;

  const PollState({
    this.definitions = const [],
    this.registerData = const {},
    this.isPolling = const {},
    this.txCount = const {},
    this.errCount = const {},
    this.activeDefinitionIndex = 0,
  });

  PollState copyWith({
    List<PollDefinition>? definitions,
    Map<String, List<RegisterValue>>? registerData,
    Map<String, bool>? isPolling,
    Map<String, int>? txCount,
    Map<String, int>? errCount,
    int? activeDefinitionIndex,
  }) {
    return PollState(
      definitions: definitions ?? this.definitions,
      registerData: registerData ?? this.registerData,
      isPolling: isPolling ?? this.isPolling,
      txCount: txCount ?? this.txCount,
      errCount: errCount ?? this.errCount,
      activeDefinitionIndex:
          activeDefinitionIndex ?? this.activeDefinitionIndex,
    );
  }
}

class PollNotifier extends StateNotifier<PollState> {
  final Ref _ref;
  ModbusMaster? _master;
  final Map<String, Timer> _pollTimers = {};

  PollNotifier(this._ref) : super(const PollState());

  /// Initialize the master with the current transport.
  /// Skips re-initialization if the same transport and ADU type are already set.
  void initMaster(ModbusMaster master) {
    if (_master != null &&
        _master!.transport == master.transport &&
        _master!.aduType == master.aduType) {
      return;
    }
    _master = master;
    _master!.onLog = (entry) {
      _ref.read(logProvider.notifier).addEntry(entry);
    };
  }

  /// Add a new poll definition.
  void addDefinition(PollDefinition def) {
    state = state.copyWith(
      definitions: [...state.definitions, def],
      registerData: {...state.registerData, def.id: <RegisterValue>[]},
      isPolling: {...state.isPolling, def.id: false},
      txCount: {...state.txCount, def.id: 0},
      errCount: {...state.errCount, def.id: 0},
    );
  }

  /// Remove a poll definition and stop its timer.
  void removeDefinition(String id) {
    stopPolling(id);
    state = state.copyWith(
      definitions: state.definitions.where((d) => d.id != id).toList(),
      registerData: Map<String, List<RegisterValue>>.from(state.registerData)
        ..remove(id),
      isPolling: Map<String, bool>.from(state.isPolling)..remove(id),
      txCount: Map<String, int>.from(state.txCount)..remove(id),
      errCount: Map<String, int>.from(state.errCount)..remove(id),
    );
  }

  /// Start polling for a definition.
  void startPolling(String definitionId) {
    final def = state.definitions.firstWhere((d) => d.id == definitionId);
    _pollTimers[definitionId]?.cancel();

    state = state.copyWith(
      isPolling: {...state.isPolling, definitionId: true},
    );

    // Immediate poll, then periodic.
    _doPoll(def);
    _pollTimers[definitionId] = Timer.periodic(
      Duration(milliseconds: def.pollIntervalMs),
      (_) => _doPoll(def),
    );
  }

  /// Stop polling for a definition.
  void stopPolling(String definitionId) {
    _pollTimers[definitionId]?.cancel();
    _pollTimers.remove(definitionId);
    state = state.copyWith(
      isPolling: {...state.isPolling, definitionId: false},
    );
  }

  /// Single read (no timer).
  Future<void> singleRead(String definitionId) async {
    final def = state.definitions.firstWhere((d) => d.id == definitionId);
    await _doPoll(def);
  }

  /// Set which definition tab is active.
  void setActiveDefinition(int index) {
    state = state.copyWith(activeDefinitionIndex: index);
  }

  /// Update a definition's parameters.
  void updateDefinition(PollDefinition updated) {
    final wasPolling = state.isPolling[updated.id] ?? false;
    if (wasPolling) stopPolling(updated.id);

    state = state.copyWith(
      definitions: state.definitions
          .map((d) => d.id == updated.id ? updated : d)
          .toList(),
    );

    if (wasPolling) startPolling(updated.id);
  }

  Future<void> _doPoll(PollDefinition def) async {
    if (_master == null) return;
    try {
      List<int> values;

      switch (def.functionCode) {
        case 1:
          final coils = await _master!.readCoils(
            slaveId: def.slaveId,
            startAddress: def.startAddress,
            quantity: def.quantity,
          );
          values = coils.map((c) => c ? 1 : 0).toList();
          break;
        case 2:
          final coils = await _master!.readDiscreteInputs(
            slaveId: def.slaveId,
            startAddress: def.startAddress,
            quantity: def.quantity,
          );
          values = coils.map((c) => c ? 1 : 0).toList();
          break;
        case 3:
          values = await _master!.readHoldingRegisters(
            slaveId: def.slaveId,
            startAddress: def.startAddress,
            quantity: def.quantity,
          );
          break;
        case 4:
          values = await _master!.readInputRegisters(
            slaveId: def.slaveId,
            startAddress: def.startAddress,
            quantity: def.quantity,
          );
          break;
        default:
          return;
      }

      // Convert to RegisterValue list.
      final registerValues = List<RegisterValue>.generate(values.length, (i) {
        final existing = state.registerData[def.id];
        return RegisterValue(
          address: def.startAddress + i,
          rawValue: values[i],
          alias: (existing != null && i < existing.length)
              ? existing[i].alias
              : (def.aliases.length > i ? def.aliases[i] : ''),
          format: (existing != null && i < existing.length)
              ? existing[i].format
              : DataFormat.unsigned16,
        );
      });

      state = state.copyWith(
        registerData: {...state.registerData, def.id: registerValues},
        txCount: {
          ...state.txCount,
          def.id: (state.txCount[def.id] ?? 0) + 1,
        },
      );

      // Feed data to chart provider for real-time plotting.
      _ref.read(chartProvider.notifier).addDataPoints(state.registerData);
    } catch (e) {
      state = state.copyWith(
        errCount: {
          ...state.errCount,
          def.id: (state.errCount[def.id] ?? 0) + 1,
        },
      );
    }
  }

  /// Write to a register (FC06).
  Future<void> writeRegister({
    required int slaveId,
    required int address,
    required int value,
  }) async {
    await _master?.writeSingleRegister(
      slaveId: slaveId,
      address: address,
      value: value,
    );
  }

  /// Write multiple registers (FC16).
  Future<void> writeMultipleRegisters({
    required int slaveId,
    required int startAddress,
    required List<int> values,
  }) async {
    await _master?.writeMultipleRegisters(
      slaveId: slaveId,
      startAddress: startAddress,
      values: values,
    );
  }

  /// Write coil (FC05).
  Future<void> writeCoil({
    required int slaveId,
    required int address,
    required bool value,
  }) async {
    await _master?.writeSingleCoil(
      slaveId: slaveId,
      address: address,
      value: value,
    );
  }

  /// Update alias for a register in a definition.
  void updateAlias(String definitionId, int registerIndex, String alias) {
    final data = state.registerData[definitionId];
    if (data == null || registerIndex >= data.length) return;
    final updated = List<RegisterValue>.from(data);
    updated[registerIndex] = updated[registerIndex].copyWith(alias: alias);
    state = state.copyWith(
      registerData: {...state.registerData, definitionId: updated},
    );
  }

  /// Update display format for a register.
  void updateFormat(
      String definitionId, int registerIndex, DataFormat format) {
    final data = state.registerData[definitionId];
    if (data == null || registerIndex >= data.length) return;
    final updated = List<RegisterValue>.from(data);
    updated[registerIndex] = updated[registerIndex].copyWith(format: format);
    state = state.copyWith(
      registerData: {...state.registerData, definitionId: updated},
    );
  }

  @override
  void dispose() {
    for (final timer in _pollTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }
}

final pollProvider =
    StateNotifierProvider<PollNotifier, PollState>((ref) {
  return PollNotifier(ref);
});
