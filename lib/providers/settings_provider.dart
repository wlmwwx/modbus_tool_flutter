import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/config_storage.dart';

/// Locale preference. null means system default.
final localeProvider = StateProvider<Locale?>((ref) => null);

class SettingsState {
  final List<String> profileNames;
  final String? activeProfile;

  const SettingsState({this.profileNames = const [], this.activeProfile});
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  Future<void> loadProfileList() async {
    final names = await ConfigStorage.listProfiles();
    state = SettingsState(
      profileNames: names.where((n) => n != '_last_session').toList(),
      activeProfile: state.activeProfile,
    );
  }

  Future<void> saveProfile(String name, AppConfig config) async {
    await ConfigStorage.saveProfile(name, config);
    await loadProfileList();
    state = SettingsState(
      profileNames: state.profileNames,
      activeProfile: name,
    );
  }

  Future<AppConfig?> loadProfile(String name) async {
    final config = await ConfigStorage.loadProfile(name);
    if (config != null) {
      state = SettingsState(
        profileNames: state.profileNames,
        activeProfile: name,
      );
    }
    return config;
  }

  Future<void> deleteProfile(String name) async {
    await ConfigStorage.deleteProfile(name);
    await loadProfileList();
    if (state.activeProfile == name) {
      state = SettingsState(
        profileNames: state.profileNames,
        activeProfile: null,
      );
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
