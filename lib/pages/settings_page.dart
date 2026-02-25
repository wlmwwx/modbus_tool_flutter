import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          const ConnectionForm(),
          const Divider(height: 1),
          _buildLanguageSection(),
          const Divider(height: 1),
          _buildProfileSection(settings),
        ],
      ),
    );
  }

  Widget _buildLanguageSection() {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.language,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<Locale?>(
            segments: [
              ButtonSegment(
                value: null,
                label: Text(l10n.systemDefault),
              ),
              const ButtonSegment(
                value: Locale('en'),
                label: Text('English'),
              ),
              const ButtonSegment(
                value: Locale('zh'),
                label: Text('中文'),
              ),
            ],
            selected: {locale},
            onSelectionChanged: (selection) {
              ref.read(localeProvider.notifier).state = selection.first;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(SettingsState settings) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profiles,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          // Save current config as profile
          FilledButton.icon(
            onPressed: _showSaveDialog,
            icon: const Icon(Icons.save),
            label: Text(l10n.saveProfile),
          ),
          const SizedBox(height: 12),
          if (settings.profileNames.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  l10n.noSavedProfiles,
                  style: const TextStyle(color: Colors.grey),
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
    final l10n = context.l10n;
    return ListTile(
      leading: Icon(
        isActive ? Icons.check_circle : Icons.description_outlined,
        color: isActive ? Colors.green : null,
      ),
      title: Text(name),
      subtitle: isActive ? Text(l10n.active) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.upload),
            tooltip: l10n.loadProfile,
            onPressed: () => _loadProfile(name),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.deleteProfile,
            onPressed: () => _confirmDelete(name),
          ),
        ],
      ),
    );
  }

  Future<void> _showSaveDialog() async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.saveProfileTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.profileName,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.pop(context, text);
              }
            },
            child: Text(l10n.save),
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
        SnackBar(content: Text(l10n.profileSaved(name))),
      );
    }
  }

  Future<void> _loadProfile(String name) async {
    final l10n = context.l10n;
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
        SnackBar(content: Text(l10n.profileLoaded(name))),
      );
    }
  }

  Future<void> _confirmDelete(String name) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProfileTitle),
        content: Text(l10n.confirmDeleteProfile(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).deleteProfile(name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileDeleted(name))),
        );
      }
    }
  }
}
