import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/connection_config.dart';
import '../models/poll_definition.dart';
import '../models/register_data.dart';
import '../providers/connection_provider.dart';
import '../providers/poll_provider.dart';
import '../services/modbus_master.dart';
import '../widgets/connection_status_bar.dart';
import '../widgets/format_selector.dart';
import '../widgets/poll_definition_dialog.dart';
import '../widgets/register_table.dart';
import '../widgets/realtime_chart.dart';
import '../widgets/write_dialog.dart';
import '../services/data_export.dart';

class PollPage extends ConsumerStatefulWidget {
  const PollPage({super.key});

  @override
  ConsumerState<PollPage> createState() => _PollPageState();
}

class _PollPageState extends ConsumerState<PollPage>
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
        ref.read(pollProvider.notifier).setActiveDefinition(
              _tabController!.index,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pollState = ref.watch(pollProvider);
    final definitions = pollState.definitions;

    _syncTabController(definitions.length);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pollTitle),
        bottom: definitions.isEmpty || _tabController == null
            ? null
            : TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: [
                  for (final def in definitions)
                    Tab(
                      text: def.name.isEmpty
                          ? 'ID:${def.slaveId} FC:${def.functionCode.toString().padLeft(2, '0')}'
                          : def.name,
                    ),
                ],
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: l10n.exportCsv,
            onPressed: () => _exportCurrentRegisters(),
          ),
          IconButton(
            icon: const Icon(Icons.show_chart),
            tooltip: l10n.realtimeChart,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChartPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.addDefinition,
            onPressed: () async {
              final def = await PollDefinitionDialog.show(context);
              if (def != null) {
                ref.read(pollProvider.notifier).addDefinition(def);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectionStatusBar(),
          Expanded(
            child: definitions.isEmpty || _tabController == null
                ? Center(
                    child: Text(l10n.tapToAdd),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: definitions
                        .map((def) => _buildDefinitionView(def, pollState))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefinitionView(PollDefinition def, PollState pollState) {
    final l10n = context.l10n;
    final registers = pollState.registerData[def.id] ?? [];
    final isPolling = pollState.isPolling[def.id] ?? false;
    final txCount = pollState.txCount[def.id] ?? 0;
    final errCount = pollState.errCount[def.id] ?? 0;

    return Column(
      children: [
        // Definition info bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'ID:${def.slaveId}  '
                  'FC:${def.functionCode.toString().padLeft(2, '0')}  '
                  'Addr:${def.startAddress}  '
                  'Qty:${def.quantity}  '
                  'Rate:${def.pollIntervalMs}ms',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                ),
              ),
              // Edit definition
              IconButton(
                icon: const Icon(Icons.edit, size: 18),
                tooltip: l10n.editDefinition,
                onPressed: () async {
                  final updated =
                      await PollDefinitionDialog.show(context, existing: def);
                  if (updated != null) {
                    ref.read(pollProvider.notifier).updateDefinition(updated);
                  }
                },
                visualDensity: VisualDensity.compact,
              ),
              // Delete definition
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                tooltip: l10n.removeDefinition,
                onPressed: () {
                  ref.read(pollProvider.notifier).removeDefinition(def.id);
                },
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),

        // Register table
        Expanded(
          child: RegisterTable(
            registers: registers,
            addressPrefix: _getAddressPrefix(def.functionCode),
            onTap: (index) => _showWriteDialog(def, registers, index),
            onLongPress: (index) {
              if (index < registers.length) {
                FormatSelector.show(
                  context,
                  currentFormat: registers[index].format,
                  onFormatChanged: (format) => ref
                      .read(pollProvider.notifier)
                      .updateFormat(def.id, index, format),
                );
              }
            },
          ),
        ),

        // Bottom control bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Row(
            children: [
              Text(
                l10n.txCount(txCount),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(width: 16),
              Text(
                l10n.errCount(errCount),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: errCount > 0 ? Colors.red : null,
                    ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(isPolling ? Icons.pause : Icons.play_arrow),
                tooltip: isPolling ? l10n.stopPolling : l10n.startPolling,
                onPressed: () {
                  if (isPolling) {
                    ref.read(pollProvider.notifier).stopPolling(def.id);
                  } else {
                    _startPolling(def.id);
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: l10n.singleRead,
                onPressed: () => _singleRead(def.id),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _startPolling(String defId) {
    if (!_ensureMaster()) return;
    ref.read(pollProvider.notifier).startPolling(defId);
  }

  Future<void> _exportCurrentRegisters() async {
    final l10n = context.l10n;
    final pollState = ref.read(pollProvider);
    final definitions = pollState.definitions;
    if (definitions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noDataToExport)),
      );
      return;
    }
    final activeIndex =
        pollState.activeDefinitionIndex.clamp(0, definitions.length - 1);
    final def = definitions[activeIndex];
    final registers = pollState.registerData[def.id] ?? [];
    if (registers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noRegisterDataToExport)),
      );
      return;
    }
    try {
      final title = def.name.isNotEmpty
          ? def.name
          : 'slave${def.slaveId}_fc${def.functionCode}';
      await DataExport.exportSnapshot(registers: registers, title: title);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportFailed(e.toString()))),
        );
      }
    }
  }

  void _singleRead(String defId) {
    if (!_ensureMaster()) return;
    ref.read(pollProvider.notifier).singleRead(defId);
  }

  /// Initialize the ModbusMaster on the poll provider if a transport is
  /// available. Returns true if ready, false otherwise (shows a SnackBar).
  bool _ensureMaster() {
    final connNotifier = ref.read(connectionProvider.notifier);
    final transport = connNotifier.clientTransport;
    if (transport == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.notConnected)),
      );
      return false;
    }
    final connState = ref.read(connectionProvider);
    final aduType = _getAduType(connState.config?.type);
    final master = ModbusMaster(transport: transport, aduType: aduType);
    ref.read(pollProvider.notifier).initMaster(master);
    return true;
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

  String _getAddressPrefix(int fc) {
    switch (fc) {
      case 1:
        return '0'; // Coils
      case 2:
        return '1'; // Discrete Inputs
      case 3:
        return '4'; // Holding Registers
      case 4:
        return '3'; // Input Registers
      default:
        return '';
    }
  }

  Future<void> _showWriteDialog(
    PollDefinition def,
    List<RegisterValue> registers,
    int index,
  ) async {
    if (index >= registers.length) return;
    final reg = registers[index];
    final isCoil = def.functionCode == 1;

    // Only allow writes for writable function codes (FC01 coils, FC03 holding).
    if (def.functionCode != 1 && def.functionCode != 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.readOnly)),
      );
      return;
    }

    final result = await WriteDialog.show(
      context,
      slaveId: def.slaveId,
      address: reg.address,
      currentValue: reg.rawValue,
      isCoil: isCoil,
    );
    if (result == null) return;
    if (!mounted) return;

    if (!_ensureMaster()) return;

    try {
      if (isCoil) {
        await ref.read(pollProvider.notifier).writeCoil(
              slaveId: def.slaveId,
              address: reg.address,
              value: result.value != 0,
            );
      } else if (result.useMultipleWrite) {
        await ref.read(pollProvider.notifier).writeMultipleRegisters(
              slaveId: def.slaveId,
              startAddress: reg.address,
              values: [result.value],
            );
      } else {
        await ref.read(pollProvider.notifier).writeRegister(
              slaveId: def.slaveId,
              address: reg.address,
              value: result.value,
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.writeFailed(e.toString()))),
        );
      }
    }
  }
}
