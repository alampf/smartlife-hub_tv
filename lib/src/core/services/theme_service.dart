import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage_service.dart';

final themeServiceProvider = Provider<ThemeService>((ref) {
  return ThemeService(ref.watch(storageServiceProvider));
});

class ThemeService {
  ThemeService(this._storageService);

  static const _themeModeKey = 'theme_mode';

  final StorageService _storageService;

  Future<ThemeMode> readThemeMode() async {
    final value = await _storageService.readString(_themeModeKey);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode themeMode) {
    return _storageService.writeString(_themeModeKey, themeMode.name);
  }
}
