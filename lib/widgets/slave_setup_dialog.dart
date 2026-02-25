import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../models/slave_config.dart';

class SlaveSetupDialog extends StatefulWidget {
  final SlaveConfig? existing;

  const SlaveSetupDialog({super.key, this.existing});

  static Future<SlaveConfig?> show(
    BuildContext context, {
    SlaveConfig? existing,
  }) {
    return showDialog<SlaveConfig>(
      context: context,
      builder: (_) => SlaveSetupDialog(existing: existing),
    );
  }

  @override
  State<SlaveSetupDialog> createState() => _SlaveSetupDialogState();
}

class _SlaveSetupDialogState extends State<SlaveSetupDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _slaveIdController;
  late final TextEditingController _coilCountController;
  late final TextEditingController _discreteInputCountController;
  late final TextEditingController _inputRegisterCountController;
  late final TextEditingController _holdingRegisterCountController;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _slaveIdController =
        TextEditingController(text: (e?.slaveId ?? 1).toString());
    _coilCountController =
        TextEditingController(text: (e?.coilCount ?? 100).toString());
    _discreteInputCountController =
        TextEditingController(text: (e?.discreteInputCount ?? 100).toString());
    _inputRegisterCountController =
        TextEditingController(text: (e?.inputRegisterCount ?? 100).toString());
    _holdingRegisterCountController =
        TextEditingController(text: (e?.holdingRegisterCount ?? 100).toString());
  }

  @override
  void dispose() {
    _slaveIdController.dispose();
    _coilCountController.dispose();
    _discreteInputCountController.dispose();
    _inputRegisterCountController.dispose();
    _holdingRegisterCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.editSlave : l10n.newSlave),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _slaveIdController,
                decoration: InputDecoration(
                  labelText: l10n.slaveId,
                  border: const OutlineInputBorder(),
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
              TextFormField(
                controller: _coilCountController,
                decoration: InputDecoration(
                  labelText: l10n.coilCount,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 1 || v > 65535) {
                    return 'Enter 1-65535';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _discreteInputCountController,
                decoration: InputDecoration(
                  labelText: l10n.diCount,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 1 || v > 65535) {
                    return 'Enter 1-65535';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _inputRegisterCountController,
                decoration: InputDecoration(
                  labelText: l10n.irCount,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 1 || v > 65535) {
                    return 'Enter 1-65535';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _holdingRegisterCountController,
                decoration: InputDecoration(
                  labelText: l10n.hrCount,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final v = int.tryParse(value ?? '');
                  if (v == null || v < 1 || v > 65535) {
                    return 'Enter 1-65535';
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
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? l10n.update : l10n.add),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final config = SlaveConfig(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      slaveId: int.parse(_slaveIdController.text),
      coilCount: int.parse(_coilCountController.text),
      discreteInputCount: int.parse(_discreteInputCountController.text),
      inputRegisterCount: int.parse(_inputRegisterCountController.text),
      holdingRegisterCount: int.parse(_holdingRegisterCountController.text),
    );
    Navigator.of(context).pop(config);
  }
}
