import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/connection_config.dart';
import '../models/register_data.dart';
import '../providers/connection_provider.dart';
import '../providers/slave_provider.dart';
import '../services/modbus_master.dart' show AduType;
import '../widgets/format_selector.dart';
import '../widgets/register_table.dart';
import '../widgets/slave_setup_dialog.dart';

class SlavePage extends ConsumerStatefulWidget {
  const SlavePage({super.key});

  @override
  ConsumerState<SlavePage> createState() => _SlavePageState();
}

class _SlavePageState extends ConsumerState<SlavePage>
    with TickerProviderStateMixin {
  TabController? _tabController;

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _syncTabController(int length) {
    if (_tabController != null && _tabController!.length == length) return;

    final previousIndex = _tabController?.index ?? 0;
    _tabController?.dispose();

    if (length == 0) {
      _tabController = null;
      return;
    }

    _tabController = TabController(
      length: length,
      vsync: this,
      initialIndex: previousIndex.clamp(0, length - 1),
    );
    _tabController!.addListener(() {
      if (!_tabController!.indexIsChanging) {
        ref.read(slaveProvider.notifier).setActiveConfig(
              _tabController!.index,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slaveState = ref.watch(slaveProvider);
    final connectionState = ref.watch(connectionProvider);

    _syncTabController(slaveState.configs.length);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.slaveTitle),
        bottom: slaveState.configs.isEmpty || _tabController == null
            ? null
            : TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: [
                  for (final config in slaveState.configs)
                    Tab(text: 'ID: ${config.slaveId}'),
                ],
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.addSlave,
            onPressed: _addSlave,
          ),
        ],
      ),
      body: Column(
        children: [
          // Listen status bar
          _buildListenStatusBar(slaveState, connectionState),
          // Data area selector
          _buildDataAreaSelector(slaveState),
          // Register table (editable)
          Expanded(child: _buildContent(slaveState)),
          // Bottom bar with stats and start/stop button
          _buildBottomBar(slaveState),
        ],
      ),
    );
  }

  Widget _buildListenStatusBar(
      SlaveState slaveState, ConnectionState connState) {
    final l10n = context.l10n;
    final isListening = slaveState.isListening;
    final theme = Theme.of(context);

    final config = connState.config;
    final int portValue;
    if (config != null) {
      portValue = config.port;
    } else {
      portValue = 502;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isListening
          ? Colors.green.withValues(alpha: 0.1)
          : theme.colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Icon(
            isListening ? Icons.wifi_tethering : Icons.wifi_tethering_off,
            size: 18,
            color: isListening ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isListening ? l10n.listening(portValue) : l10n.notListening,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: isListening ? Colors.green : null,
              ),
            ),
          ),
          if (isListening && config != null)
            Text(
              config.type.name.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDataAreaSelector(SlaveState slaveState) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SegmentedButton<DataArea>(
        segments: [
          ButtonSegment(value: DataArea.coils, label: Text(l10n.coils)),
          ButtonSegment(value: DataArea.discreteInputs, label: Text(l10n.discreteInputs)),
          ButtonSegment(value: DataArea.inputRegisters, label: Text(l10n.inputRegisters)),
          ButtonSegment(value: DataArea.holdingRegisters, label: Text(l10n.holdingRegisters)),
        ],
        selected: {slaveState.activeDataArea},
        onSelectionChanged: (s) =>
            ref.read(slaveProvider.notifier).setActiveDataArea(s.first),
      ),
    );
  }

  Widget _buildContent(SlaveState slaveState) {
    final l10n = context.l10n;
    if (slaveState.configs.isEmpty) {
      return Center(child: Text(l10n.tapToAddSlave));
    }

    final activeConfig = slaveState.configs[slaveState.activeConfigIndex];
    final areaData = slaveState.registerData[activeConfig.id];
    final registers = areaData?[slaveState.activeDataArea] ?? [];
    final prefix = _getPrefix(slaveState.activeDataArea);

    return RegisterTable(
      registers: registers,
      editable: true,
      addressPrefix: prefix,
      onTap: (index) => _editRegister(
        activeConfig.id,
        slaveState.activeDataArea,
        index,
        registers[index],
      ),
      onLongPress: (index) {
        if (index < registers.length) {
          FormatSelector.show(
            context,
            currentFormat: registers[index].format,
            onFormatChanged: (f) => ref
                .read(slaveProvider.notifier)
                .updateFormat(activeConfig.id, slaveState.activeDataArea, index, f),
          );
        }
      },
    );
  }

  Widget _buildBottomBar(SlaveState slaveState) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          Text(
            l10n.reqCount(slaveState.requestCount),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(width: 16),
          Text(
            l10n.errCount(slaveState.errorCount),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: slaveState.errorCount > 0 ? Colors.red : null,
                ),
          ),
          const Spacer(),
          FilledButton.icon(
            icon: Icon(
                slaveState.isListening ? Icons.stop : Icons.play_arrow),
            label: Text(slaveState.isListening ? l10n.stopListening : l10n.startListening),
            onPressed:
                slaveState.isListening ? _stopListening : _startListening,
          ),
        ],
      ),
    );
  }

  Future<void> _addSlave() async {
    final config = await SlaveSetupDialog.show(context);
    if (config != null) {
      ref.read(slaveProvider.notifier).addConfig(config);
    }
  }

  void _startListening() {
    final l10n = context.l10n;
    final slaveState = ref.read(slaveProvider);
    if (slaveState.configs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.addSlaveFirst)),
      );
      return;
    }

    final connState = ref.read(connectionProvider);
    final config =
        connState.config ?? const ConnectionConfig(type: ConnectionType.tcp);
    final aduType = _getAduType(config.type);

    // Create the server transport via connection provider.
    ref.read(connectionProvider.notifier).startAsServer(config).then((_) {
      final serverTransport =
          ref.read(connectionProvider.notifier).serverTransport;
      if (serverTransport == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.failedToStartServer)),
          );
        }
        return;
      }
      // Start slave processing on the already-started transport.
      ref.read(slaveProvider.notifier).startProcessing(
            serverTransport: serverTransport,
            aduType: aduType,
          );
    }).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.startFailed(e.toString()))),
        );
      }
    });
  }

  Future<void> _stopListening() async {
    await ref.read(slaveProvider.notifier).stopListening();
    await ref.read(connectionProvider.notifier).disconnect();
  }

  void _editRegister(
      String configId, DataArea area, int index, RegisterValue reg) {
    final l10n = context.l10n;
    if (area == DataArea.coils || area == DataArea.discreteInputs) {
      // Toggle boolean value
      ref.read(slaveProvider.notifier).setRegisterValue(
            configId: configId,
            area: area,
            address: reg.address,
            value: reg.rawValue == 0 ? 1 : 0,
          );
    } else {
      // Show edit dialog for register value
      showDialog(
        context: context,
        builder: (ctx) {
          final controller =
              TextEditingController(text: reg.rawValue.toString());
          return AlertDialog(
            title: Text(l10n.editRegister(reg.address)),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.value,
                border: const OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () {
                  final value = int.tryParse(controller.text) ?? 0;
                  ref.read(slaveProvider.notifier).setRegisterValue(
                        configId: configId,
                        area: area,
                        address: reg.address,
                        value: value,
                      );
                  Navigator.pop(ctx);
                },
                child: Text(l10n.set),
              ),
            ],
          );
        },
      );
    }
  }

  AduType _getAduType(ConnectionType? type) {
    switch (type) {
      case ConnectionType.rtuOverTcp:
      case ConnectionType.rtuOverUdp:
      case ConnectionType.ble:
        return AduType.rtu;
      default:
        return AduType.tcp;
    }
  }

  String _getPrefix(DataArea area) {
    switch (area) {
      case DataArea.coils:
        return '0';
      case DataArea.discreteInputs:
        return '1';
      case DataArea.inputRegisters:
        return '3';
      case DataArea.holdingRegisters:
        return '4';
    }
  }
}
