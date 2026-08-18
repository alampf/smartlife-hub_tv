import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/theme_service.dart';

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadSavedThemeMode();
    return ThemeMode.system;
  }

  void setThemeMode(ThemeMode themeMode) {
    state = themeMode;
    ref.read(themeServiceProvider).saveThemeMode(themeMode);
  }

  Future<void> _loadSavedThemeMode() async {
    final savedMode = await ref.read(themeServiceProvider).readThemeMode();
    state = savedMode;
  }
}
