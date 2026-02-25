import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/connection_config.dart';
import '../providers/connection_provider.dart';
import '../providers/poll_provider.dart';
import '../providers/settings_provider.dart';
import '../services/config_storage.dart';
import '../widgets/connection_form.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  void initState() {
    super.initState();
    // Load profile list on init.
    Future.microtask(() {
      ref.read(settingsProvider.notifier).loadProfileList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ConnectionForm(),
          const Divider(height: 1),
          _buildProfileSection(settings),
        ],
      ),
    );
  }

  Widget _buildProfileSection(SettingsState settings) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Configuration Profiles',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          // Save current config as profile
          FilledButton.icon(
            onPressed: _showSaveDialog,
            icon: const Icon(Icons.save),
            label: const Text('Save Current Config as Profile'),
          ),
          const SizedBox(height: 12),
          if (settings.profileNames.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No saved profiles',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...settings.profileNames.map((name) => _buildProfileTile(
                  name,
                  isActive: settings.activeProfile == name,
                )),
        ],
      ),
    );
  }

  Widget _buildProfileTile(String name, {required bool isActive}) {
    return ListTile(
      leading: Icon(
        isActive ? Icons.check_circle : Icons.description_outlined,
        color: isActive ? Colors.green : null,
      ),
      title: Text(name),
      subtitle: isActive ? const Text('Active') : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.upload),
            tooltip: 'Load profile',
            onPressed: () => _loadProfile(name),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete profile',
            onPressed: () => _confirmDelete(name),
          ),
        ],
      ),
    );
  }

  Future<void> _showSaveDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Profile'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Profile name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.pop(context, text);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.isEmpty) return;

    final connState = ref.read(connectionProvider);
    final pollState = ref.read(pollProvider);

    final config = AppConfig(
      name: name,
      connectionConfig: connState.config ??
          const ConnectionConfig(type: ConnectionType.tcp),
      pollDefinitions: pollState.definitions,
    );

    await ref.read(settingsProvider.notifier).saveProfile(name, config);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile "$name" saved')),
      );
    }
  }

  Future<void> _loadProfile(String name) async {
    final config =
        await ref.read(settingsProvider.notifier).loadProfile(name);
    if (config == null) return;

    // Restore poll definitions.
    final pollNotifier = ref.read(pollProvider.notifier);
    // Remove existing definitions first.
    final currentDefs = ref.read(pollProvider).definitions;
    for (final def in currentDefs) {
      pollNotifier.removeDefinition(def.id);
    }
    // Add loaded definitions.
    for (final def in config.pollDefinitions) {
      pollNotifier.addDefinition(def);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile "$name" loaded')),
      );
    }
  }

  Future<void> _confirmDelete(String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Profile'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).deleteProfile(name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile "$name" deleted')),
        );
      }
    }
  }
}
