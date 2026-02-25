import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    return AlertDialog(
      title: Text(widget.isCoil ? 'Write Coil' : 'Write Register'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Slave ID: ${widget.slaveId}  Address: ${widget.address}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
          ),
          const SizedBox(height: 16),
          if (widget.isCoil) ...[
            SwitchListTile(
              title: Text(_coilValue ? 'ON' : 'OFF'),
              value: _coilValue,
              onChanged: (v) => setState(() => _coilValue = v),
              contentPadding: EdgeInsets.zero,
            ),
          ] else ...[
            TextFormField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: 'Value',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
            ),
            const SizedBox(height: 12),
            Text(
              'Write Mode',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            RadioListTile<bool>(
              title: const Text('FC06 Write Single Register'),
              value: false,
              groupValue: _useMultipleWrite,
              onChanged: (v) {
                if (v != null) setState(() => _useMultipleWrite = v);
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            RadioListTile<bool>(
              title: const Text('FC16 Write Multiple Registers'),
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
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Write'),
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
