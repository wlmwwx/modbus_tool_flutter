import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/connection_config.dart';
import '../models/poll_definition.dart';
import '../models/slave_config.dart';

/// App configuration that can be saved/loaded.
class AppConfig {
  final ConnectionConfig connectionConfig;
  final List<PollDefinition> pollDefinitions;
  final List<SlaveConfig> slaveConfigs;
  final String name;

  const AppConfig({
    required this.connectionConfig,
    this.pollDefinitions = const [],
    this.slaveConfigs = const [],
    this.name = 'Default',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'connectionConfig': connectionConfig.toJson(),
        'pollDefinitions': pollDefinitions.map((d) => d.toJson()).toList(),
        'slaveConfigs': slaveConfigs.map((s) => s.toJson()).toList(),
      };

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
        name: json['name'] as String? ?? 'Default',
        connectionConfig: ConnectionConfig.fromJson(
            json['connectionConfig'] as Map<String, dynamic>),
        pollDefinitions: (json['pollDefinitions'] as List?)
                ?.map((d) => PollDefinition.fromJson(d as Map<String, dynamic>))
                .toList() ??
            [],
        slaveConfigs: (json['slaveConfigs'] as List?)
                ?.map((s) => SlaveConfig.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class ConfigStorage {
  static Future<Directory> _getConfigDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final configDir = Directory('${appDir.path}/modbus_profiles');
    if (!await configDir.exists()) await configDir.create(recursive: true);
    return configDir;
  }

  static Future<void> saveProfile(String name, AppConfig config) async {
    final dir = await _getConfigDir();
    final file = File('${dir.path}/$name.json');
    await file.writeAsString(jsonEncode(config.toJson()));
  }

  static Future<AppConfig?> loadProfile(String name) async {
    final dir = await _getConfigDir();
    final file = File('${dir.path}/$name.json');
    if (!await file.exists()) return null;
    final json =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return AppConfig.fromJson(json);
  }

  static Future<List<String>> listProfiles() async {
    final dir = await _getConfigDir();
    if (!await dir.exists()) return [];
    return dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .map((f) => f.path.split('/').last.replaceAll('.json', ''))
        .toList();
  }

  static Future<void> deleteProfile(String name) async {
    final dir = await _getConfigDir();
    final file = File('${dir.path}/$name.json');
    if (await file.exists()) await file.delete();
  }

  /// Last session auto-save.
  static Future<void> saveLastSession(AppConfig config) async {
    await saveProfile('_last_session', config);
  }

  static Future<AppConfig?> loadLastSession() async {
    return loadProfile('_last_session');
  }
}
