import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/poll_definition.dart';

class PollDefinitionDialog extends StatefulWidget {
  final PollDefinition? existing;

  const PollDefinitionDialog({super.key, this.existing});

  static Future<PollDefinition?> show(
    BuildContext context, {
    PollDefinition? existing,
  }) {
    return showDialog<PollDefinition>(
      context: context,
      builder: (_) => PollDefinitionDialog(existing: existing),
    );
  }

  @override
  State<PollDefinitionDialog> createState() => _PollDefinitionDialogState();
}

class _PollDefinitionDialogState extends State<PollDefinitionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _slaveIdController;
  late final TextEditingController _startAddressController;
  late final TextEditingController _quantityController;
  late final TextEditingController _intervalController;
  late int _functionCode;

  static const _functionCodes = [
    (code: 1, label: 'FC01 Read Coils'),
    (code: 2, label: 'FC02 Read Discrete Inputs'),
    (code: 3, label: 'FC03 Read Holding Registers'),
    (code: 4, label: 'FC04 Read Input Registers'),
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _slaveIdController =
        TextEditingController(text: (e?.slaveId ?? 1).toString());
    _startAddressController =
        TextEditingController(text: (e?.startAddress ?? 0).toString());
    _quantityController =
        TextEditingController(text: (e?.quantity ?? 10).toString());
    _intervalController =
        TextEditingController(text: (e?.pollIntervalMs ?? 1000).toString());
    _functionCode = e?.functionCode ?? 3;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slaveIdController.dispose();
    _startAddressController.dispose();
    _quantityController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  bool get _isCoilType => _functionCode == 1 || _functionCode == 2;
  int get _maxQuantity => _isCoilType ? 2000 : 125;

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Definition' : 'New Poll Definition'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _slaveIdController,
                decoration: const InputDecoration(
                  labelText: 'Slave ID',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 1 || v > 255) {
                    return 'Enter 1-255';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _functionCode,
                decoration: const InputDecoration(
                  labelText: 'Function Code',
                  border: OutlineInputBorder(),
                ),
                items: _functionCodes
                    .map((fc) => DropdownMenuItem(
                          value: fc.code,
                          child: Text(fc.label),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _functionCode = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _startAddressController,
                decoration: const InputDecoration(
                  labelText: 'Start Address',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 0 || v > 65535) {
                    return 'Enter 0-65535';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  border: const OutlineInputBorder(),
                  helperText: 'Max: $_maxQuantity',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 1 || v > _maxQuantity) {
                    return 'Enter 1-$_maxQuantity';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _intervalController,
                decoration: const InputDecoration(
                  labelText: 'Poll Interval (ms)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 50) {
                    return 'Min 50ms';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Update' : 'Add'),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final def = PollDefinition(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      name: _nameController.text.trim(),
      slaveId: int.parse(_slaveIdController.text),
      functionCode: _functionCode,
      startAddress: int.parse(_startAddressController.text),
      quantity: int.parse(_quantityController.text),
      pollIntervalMs: int.parse(_intervalController.text),
      aliases: widget.existing?.aliases ?? const [],
    );
    Navigator.of(context).pop(def);
  }
}
