import 'package:flutter/material.dart';

class UserSettings {
  const UserSettings({
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = false,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.languageCode = 'es',
  });

  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String languageCode;

  UserSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    String? languageCode,
  }) {
    return UserSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
