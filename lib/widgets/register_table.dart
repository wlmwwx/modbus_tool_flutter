import 'package:flutter/material.dart';

import '../models/register_data.dart';
import '../utils/value_formatter.dart';

class RegisterTable extends StatelessWidget {
  final List<RegisterValue> registers;

  /// true for Slave (inline edit), false for Poll (use write dialog).
  final bool editable;

  /// Base address for display (e.g., 40001 for holding registers).
  final int addressOffset;

  /// Prefix: "4" for holding, "3" for input, "0" for coils, "1" for DI.
  final String addressPrefix;

  final void Function(int index)? onTap;
  final void Function(int index)? onLongPress;
  final void Function(int index, int newValue)? onValueChanged;
  final void Function(int index, String alias)? onAliasChanged;

  /// Flash highlight for recently written addresses.
  final Set<int>? highlightedAddresses;

  const RegisterTable({
    super.key,
    required this.registers,
    this.editable = false,
    this.addressOffset = 0,
    this.addressPrefix = '4',
    this.onTap,
    this.onLongPress,
    this.onValueChanged,
    this.onAliasChanged,
    this.highlightedAddresses,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: registers.length,
            itemBuilder: (context, index) => _buildRow(context, index),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.bold,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          SizedBox(width: 70, child: Text('Address', style: style)),
          Expanded(flex: 2, child: Text('Value', style: style)),
          SizedBox(width: 60, child: Text('Hex', style: style)),
          Expanded(flex: 2, child: Text('Alias', style: style)),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, int index) {
    final reg = registers[index];
    final theme = Theme.of(context);
    final isHighlighted =
        highlightedAddresses?.contains(reg.address) ?? false;

    // Get next register value for 32-bit formats.
    int? nextValue;
    if (_is32BitFormat(reg.format) && index + 1 < registers.length) {
      nextValue = registers[index + 1].rawValue;
    }

    final formattedValue = ValueFormatter.format(
      reg.rawValue,
      reg.format,
      nextRegisterValue: nextValue,
    );
    final hexValue = ValueFormatter.formatHex(reg.rawValue);

    // Device address: prefix + (address + 1), e.g., "40001".
    final deviceAddress =
        '$addressPrefix${(reg.address + addressOffset + 1).toString().padLeft(4, '0')}';

    return InkWell(
      onTap: onTap != null ? () => onTap!(index) : null,
      onLongPress: onLongPress != null ? () => onLongPress!(index) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: isHighlighted
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.5)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 70,
              child: Text(
                deviceAddress,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                formattedValue,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
            SizedBox(
              width: 60,
              child: Text(
                hexValue,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(reg.alias, style: theme.textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }

  bool _is32BitFormat(DataFormat format) {
    return format == DataFormat.signed32be ||
        format == DataFormat.signed32le ||
        format == DataFormat.unsigned32be ||
        format == DataFormat.unsigned32le ||
        format == DataFormat.float32be ||
        format == DataFormat.float32le;
  }
}
