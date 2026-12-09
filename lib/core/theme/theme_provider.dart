import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

class ThemeSettings {
  const ThemeSettings({
    this.mode = ThemeMode.system,
    this.accent = AppAccent.clay,
  });

  final ThemeMode mode;
  final AppAccent accent;

  ThemeSettings copyWith({ThemeMode? mode, AppAccent? accent}) {
    return ThemeSettings(
      mode: mode ?? this.mode,
      accent: accent ?? this.accent,
    );
  }
}

class ThemeController extends StateNotifier<ThemeSettings> {
  ThemeController() : super(const ThemeSettings()) {
    _load();
  }

  static const _kMode = 'recess.theme_mode';
  static const _kAccent = 'recess.accent';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final modeStr = prefs.getString(_kMode);
    final accentStr = prefs.getString(_kAccent);
    final mode = switch (modeStr) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    state = ThemeSettings(mode: mode, accent: AppAccent.fromName(accentStr));
  }

  Future<void> setMode(ThemeMode mode) async {
    state = state.copyWith(mode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kMode, mode.name);
  }

  Future<void> setAccent(AppAccent accent) async {
    state = state.copyWith(accent: accent);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccent, accent.name);
  }
}

final themeProvider = StateNotifierProvider<ThemeController, ThemeSettings>(
  (ref) => ThemeController(),
);
