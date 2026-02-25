import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/register_data.dart';

class FormatSelector extends StatelessWidget {
  final DataFormat currentFormat;
  final void Function(DataFormat) onFormatChanged;

  const FormatSelector({
    super.key,
    required this.currentFormat,
    required this.onFormatChanged,
  });

  /// Show the format selector as a modal bottom sheet.
  static void show(
    BuildContext context, {
    required DataFormat currentFormat,
    required void Function(DataFormat) onFormatChanged,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (_) => FormatSelector(
        currentFormat: currentFormat,
        onFormatChanged: onFormatChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.displayFormat,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(),
            _buildSectionHeader(context, l10n.format16bit),
            _buildTile(context, DataFormat.unsigned16, l10n.unsigned16),
            _buildTile(context, DataFormat.signed16, l10n.signed16),
            const Divider(),
            _buildSectionHeader(context, l10n.format32bit),
            _buildTile(context, DataFormat.unsigned32be, l10n.unsigned32be),
            _buildTile(context, DataFormat.unsigned32le, l10n.unsigned32le),
            _buildTile(context, DataFormat.signed32be, l10n.signed32be),
            _buildTile(context, DataFormat.signed32le, l10n.signed32le),
            _buildTile(context, DataFormat.float32be, l10n.float32be),
            _buildTile(context, DataFormat.float32le, l10n.float32le),
            const Divider(),
            _buildSectionHeader(context, l10n.formatOther),
            _buildTile(context, DataFormat.hex, l10n.hexFormat),
            _buildTile(context, DataFormat.binary, l10n.binaryFormat),
            _buildTile(context, DataFormat.ascii, l10n.asciiFormat),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, DataFormat format, String label) {
    return RadioListTile<DataFormat>(
      title: Text(label),
      value: format,
      groupValue: currentFormat,
      onChanged: (value) {
        if (value != null) {
          onFormatChanged(value);
          Navigator.of(context).pop();
        }
      },
      dense: true,
    );
  }
}
