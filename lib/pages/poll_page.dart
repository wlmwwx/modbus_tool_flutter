import 'package:flutter/material.dart';

class PollPage extends StatelessWidget {
  const PollPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Poll (Master)')),
      body: const Center(child: Text('Poll Page')),
    );
  }
}
