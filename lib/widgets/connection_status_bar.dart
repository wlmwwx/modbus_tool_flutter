import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/connection_config.dart';
import '../providers/connection_provider.dart';

class ConnectionStatusBar extends ConsumerWidget {
  const ConnectionStatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final connState = ref.watch(connectionProvider);
    final theme = Theme.of(context);

    final Color statusColor;
    switch (connState.status) {
      case ConnectionStatus.connected:
        statusColor = Colors.green;
      case ConnectionStatus.connecting:
        statusColor = Colors.orange;
      case ConnectionStatus.error:
        statusColor = Colors.red;
      case ConnectionStatus.disconnected:
        statusColor = Colors.grey;
    }

    final config = connState.config;
    final String connectionInfo;
    final IconData typeIcon;

    if (config != null) {
      switch (config.type) {
        case ConnectionType.tcp:
          typeIcon = Icons.lan;
          connectionInfo = 'TCP  ${config.host}:${config.port}';
        case ConnectionType.udp:
          typeIcon = Icons.lan_outlined;
          connectionInfo = 'UDP  ${config.host}:${config.port}';
        case ConnectionType.rtuOverTcp:
          typeIcon = Icons.cable;
          connectionInfo = 'RTU/TCP  ${config.host}:${config.port}';
        case ConnectionType.rtuOverUdp:
          typeIcon = Icons.cable;
          connectionInfo = 'RTU/UDP  ${config.host}:${config.port}';
        case ConnectionType.ble:
          typeIcon = Icons.bluetooth;
          connectionInfo =
              'BLE  ${config.bleDeviceName ?? config.bleDeviceId ?? 'Unknown'}';
      }
    } else {
      typeIcon = Icons.link_off;
      connectionInfo = l10n.notConfigured;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Icon(typeIcon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              connectionInfo,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.circle, size: 10, color: statusColor),
        ],
      ),
    );
  }
}
