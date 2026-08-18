import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme_mode_provider.dart';
import '../../domain/entities/user_settings.dart';

final settingsProvider = NotifierProvider<SettingsController, UserSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<UserSettings> {
  @override
  UserSettings build() {
    final themeMode = ref.watch(themeModeProvider);
    return UserSettings(themeMode: themeMode);
  }

  void setThemeMode(ThemeMode themeMode) {
    ref.read(themeModeProvider.notifier).setThemeMode(themeMode);
    state = state.copyWith(themeMode: themeMode);
  }

  void setNotificationsEnabled(bool value) {
    state = state.copyWith(notificationsEnabled: value);
  }

  void setSoundEnabled(bool value) {
    state = state.copyWith(soundEnabled: value);
  }

  void setVibrationEnabled(bool value) {
    state = state.copyWith(vibrationEnabled: value);
  }
}
