import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';

class WriteResult {
  final int value;
  final bool useMultipleWrite;

  const WriteResult(this.value, this.useMultipleWrite);
}

class WriteDialog extends StatefulWidget {
  final int slaveId;
  final int address;
  final int currentValue;
  final bool isCoil;

  const WriteDialog({
    super.key,
    required this.slaveId,
    required this.address,
    required this.currentValue,
    required this.isCoil,
  });

  static Future<WriteResult?> show(
    BuildContext context, {
    required int slaveId,
    required int address,
    required int currentValue,
    required bool isCoil,
  }) {
    return showDialog<WriteResult>(
      context: context,
      builder: (_) => WriteDialog(
        slaveId: slaveId,
        address: address,
        currentValue: currentValue,
        isCoil: isCoil,
      ),
    );
  }

  @override
  State<WriteDialog> createState() => _WriteDialogState();
}

class _WriteDialogState extends State<WriteDialog> {
  late final TextEditingController _valueController;
  late bool _coilValue;
  bool _useMultipleWrite = false;

  @override
  void initState() {
    super.initState();
    _valueController =
        TextEditingController(text: widget.currentValue.toString());
    _coilValue = widget.currentValue != 0;
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.isCoil ? l10n.writeCoil : l10n.writeRegister),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.slaveId}: ${widget.slaveId}  ${l10n.address}: ${widget.address}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
          ),
          const SizedBox(height: 16),
          if (widget.isCoil) ...[
            SwitchListTile(
              title: Text(_coilValue ? l10n.coilOn : l10n.coilOff),
              value: _coilValue,
              onChanged: (v) => setState(() => _coilValue = v),
              contentPadding: EdgeInsets.zero,
            ),
          ] else ...[
            TextFormField(
              controller: _valueController,
              decoration: InputDecoration(
                labelText: l10n.value,
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.writeMode,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            RadioListTile<bool>(
              title: Text(l10n.writeSingle),
              value: false,
              groupValue: _useMultipleWrite,
              onChanged: (v) {
                if (v != null) setState(() => _useMultipleWrite = v);
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            RadioListTile<bool>(
              title: Text(l10n.writeMultiple),
              value: true,
              groupValue: _useMultipleWrite,
              onChanged: (v) {
                if (v != null) setState(() => _useMultipleWrite = v);
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.write),
        ),
      ],
    );
  }

  void _submit() {
    if (widget.isCoil) {
      Navigator.of(context).pop(WriteResult(_coilValue ? 1 : 0, false));
    } else {
      final value = int.tryParse(_valueController.text);
      if (value == null) return;
      Navigator.of(context).pop(WriteResult(value, _useMultipleWrite));
    }
  }
}
