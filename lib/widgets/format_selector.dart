import 'package:flutter/material.dart';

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
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Display Format',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(),
            _buildSectionHeader(context, '16-bit'),
            _buildTile(context, DataFormat.unsigned16, 'Unsigned 16-bit'),
            _buildTile(context, DataFormat.signed16, 'Signed 16-bit'),
            const Divider(),
            _buildSectionHeader(context, '32-bit'),
            _buildTile(
                context, DataFormat.unsigned32be, 'Unsigned 32-bit (BE)'),
            _buildTile(
                context, DataFormat.unsigned32le, 'Unsigned 32-bit (LE)'),
            _buildTile(context, DataFormat.signed32be, 'Signed 32-bit (BE)'),
            _buildTile(context, DataFormat.signed32le, 'Signed 32-bit (LE)'),
            _buildTile(context, DataFormat.float32be, 'Float 32-bit (BE)'),
            _buildTile(context, DataFormat.float32le, 'Float 32-bit (LE)'),
            const Divider(),
            _buildSectionHeader(context, 'Other'),
            _buildTile(context, DataFormat.hex, 'Hexadecimal'),
            _buildTile(context, DataFormat.binary, 'Binary'),
            _buildTile(context, DataFormat.ascii, 'ASCII'),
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
