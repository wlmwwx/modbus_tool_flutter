import 'dart:async';

import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/connection_config.dart';
import '../providers/connection_provider.dart';
import '../transport/ble_transport.dart';

class ConnectionForm extends ConsumerStatefulWidget {
  const ConnectionForm({super.key});

  @override
  ConsumerState<ConnectionForm> createState() => _ConnectionFormState();
}

class _ConnectionFormState extends ConsumerState<ConnectionForm> {
  ConnectionType _selectedType = ConnectionType.tcp;
  final _hostController = TextEditingController(text: '192.168.1.1');
  final _portController = TextEditingController(text: '502');
  final _timeoutController = TextEditingController(text: '1000');
  bool _autoReconnect = true;

  // BLE fields
  final _serviceUuidController = TextEditingController(text: 'FFE0');
  final _charUuidController = TextEditingController(text: 'FFE1');
  int _bleBaudRate = 9600;
  String? _selectedBleDeviceId;
  String? _selectedBleDeviceName;

  // BLE scan state
  bool _isScanning = false;
  final List<ScanResult> _scanResults = [];
  StreamSubscription<ScanResult>? _scanSubscription;

  static const _baudRates = [1200, 2400, 4800, 9600, 19200, 38400, 57600, 115200];

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _timeoutController.dispose();
    _serviceUuidController.dispose();
    _charUuidController.dispose();
    _scanSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connectionState = ref.watch(connectionProvider);
    final isConnected = connectionState.status == ConnectionStatus.connected;
    final isConnecting = connectionState.status == ConnectionStatus.connecting;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Connection Type Selector
          _buildTypeSelector(isConnected || isConnecting),
          const SizedBox(height: 16),

          // Type-specific fields
          if (_selectedType == ConnectionType.ble)
            _buildBleFields(isConnected || isConnecting)
          else
            _buildNetworkFields(isConnected || isConnecting),

          const SizedBox(height: 24),

          // Connection status
          _buildStatusIndicator(connectionState),
          const SizedBox(height: 16),

          // Connect/Disconnect button
          FilledButton.icon(
            onPressed: isConnecting ? null : (isConnected ? _disconnect : _connect),
            icon: Icon(isConnected ? Icons.link_off : Icons.link),
            label: Text(isConnected ? l10n.disconnect : l10n.connect),
            style: FilledButton.styleFrom(
              backgroundColor: isConnected ? Colors.red : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector(bool disabled) {
    return SegmentedButton<ConnectionType>(
      segments: const [
        ButtonSegment(value: ConnectionType.tcp, label: Text('TCP')),
        ButtonSegment(value: ConnectionType.udp, label: Text('UDP')),
        ButtonSegment(value: ConnectionType.rtuOverTcp, label: Text('RTU/TCP')),
        ButtonSegment(value: ConnectionType.rtuOverUdp, label: Text('RTU/UDP')),
        ButtonSegment(value: ConnectionType.ble, label: Text('BLE')),
      ],
      selected: {_selectedType},
      onSelectionChanged: disabled
          ? null
          : (selection) => setState(() => _selectedType = selection.first),
    );
  }

  Widget _buildNetworkFields(bool disabled) {
    final l10n = context.l10n;
    return Column(
      children: [
        TextField(
          controller: _hostController,
          enabled: !disabled,
          decoration: InputDecoration(
            labelText: l10n.host,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _portController,
          enabled: !disabled,
          decoration: InputDecoration(
            labelText: l10n.port,
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _timeoutController,
          enabled: !disabled,
          decoration: InputDecoration(
            labelText: l10n.timeout,
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: Text(l10n.autoReconnect),
          value: _autoReconnect,
          onChanged: disabled ? null : (v) => setState(() => _autoReconnect = v),
        ),
      ],
    );
  }

  Widget _buildBleFields(bool disabled) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Scan button
        OutlinedButton.icon(
          onPressed: disabled ? null : (_isScanning ? _stopScan : _startScan),
          icon: _isScanning
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.bluetooth_searching),
          label: Text(_isScanning ? l10n.scanning : l10n.scanDevices),
        ),
        const SizedBox(height: 12),

        // Device dropdown
        DropdownButtonFormField<String>(
          value: _selectedBleDeviceId,
          decoration: InputDecoration(
            labelText: l10n.device,
            border: const OutlineInputBorder(),
          ),
          items: _scanResults.map((r) {
            final name = r.device.platformName.isNotEmpty
                ? r.device.platformName
                : r.device.remoteId.str;
            return DropdownMenuItem(
              value: r.device.remoteId.str,
              child: Text(name, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: disabled
              ? null
              : (value) {
                  setState(() {
                    _selectedBleDeviceId = value;
                    final match = _scanResults
                        .where((r) => r.device.remoteId.str == value);
                    if (match.isNotEmpty) {
                      final name = match.first.device.platformName;
                      _selectedBleDeviceName = name.isNotEmpty ? name : value;
                    }
                  });
                },
          hint: Text(l10n.selectDevice),
        ),
        const SizedBox(height: 12),

        // Service UUID
        TextField(
          controller: _serviceUuidController,
          enabled: !disabled,
          decoration: InputDecoration(
            labelText: l10n.serviceUuid,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        // Characteristic UUID
        TextField(
          controller: _charUuidController,
          enabled: !disabled,
          decoration: InputDecoration(
            labelText: l10n.charUuid,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),

        // Baud Rate
        DropdownButtonFormField<int>(
          value: _bleBaudRate,
          decoration: InputDecoration(
            labelText: l10n.baudRate,
            border: const OutlineInputBorder(),
          ),
          items: _baudRates
              .map((rate) => DropdownMenuItem(
                    value: rate,
                    child: Text(rate.toString()),
                  ))
              .toList(),
          onChanged: disabled
              ? null
              : (value) {
                  if (value != null) setState(() => _bleBaudRate = value);
                },
        ),
        const SizedBox(height: 12),

        // Timeout
        TextField(
          controller: _timeoutController,
          enabled: !disabled,
          decoration: InputDecoration(
            labelText: l10n.timeout,
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(ConnectionState connectionState) {
    final l10n = context.l10n;
    final Color color;
    final IconData icon;
    final String label;
    final Widget? trailing;

    switch (connectionState.status) {
      case ConnectionStatus.disconnected:
        color = Colors.grey;
        icon = Icons.circle;
        label = l10n.disconnected;
        trailing = null;
      case ConnectionStatus.connecting:
        color = Colors.orange;
        icon = Icons.circle;
        label = l10n.connecting;
        trailing = const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case ConnectionStatus.connected:
        color = Colors.green;
        icon = Icons.check_circle;
        label = l10n.connected;
        trailing = null;
      case ConnectionStatus.error:
        color = Colors.red;
        icon = Icons.error;
        label = connectionState.errorMessage ?? l10n.connectionError;
        trailing = null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  void _startScan() {
    setState(() {
      _isScanning = true;
      _scanResults.clear();
    });

    _scanSubscription = BleScanner.scan().listen(
      (result) {
        // Avoid duplicates by device ID.
        final exists = _scanResults.any(
          (r) => r.device.remoteId.str == result.device.remoteId.str,
        );
        if (!exists) {
          setState(() => _scanResults.add(result));
        }
      },
      onDone: () {
        setState(() => _isScanning = false);
      },
      onError: (_) {
        setState(() => _isScanning = false);
      },
    );
  }

  void _stopScan() {
    BleScanner.stopScan();
    _scanSubscription?.cancel();
    _scanSubscription = null;
    setState(() => _isScanning = false);
  }

  void _connect() {
    final config = ConnectionConfig(
      type: _selectedType,
      host: _hostController.text,
      port: int.tryParse(_portController.text) ?? 502,
      timeoutMs: int.tryParse(_timeoutController.text) ?? 1000,
      autoReconnect: _autoReconnect,
      bleDeviceId: _selectedBleDeviceId,
      bleDeviceName: _selectedBleDeviceName,
      bleServiceUuid: _serviceUuidController.text,
      bleCharUuid: _charUuidController.text,
      bleBaudRate: _bleBaudRate,
    );
    ref.read(connectionProvider.notifier).connectAsClient(config);
  }

  void _disconnect() {
    ref.read(connectionProvider.notifier).disconnect();
  }
}
