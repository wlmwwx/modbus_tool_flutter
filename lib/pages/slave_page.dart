import 'package:flutter/material.dart';

class SlavePage extends StatelessWidget {
  const SlavePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Slave (Server)')),
      body: const Center(child: Text('Slave Page')),
    );
  }
}
