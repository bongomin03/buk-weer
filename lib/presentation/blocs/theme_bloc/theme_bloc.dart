import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/theme_service.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc(this._themeService) : super(ThemeState.initial()) {
    on<LoadTheme>(_onLoadTheme);
    on<ToggleTheme>(_onToggleTheme);
    on<SetThemeMode>(_onSetThemeMode);
    on<SystemThemeChanged>(_onSystemThemeChanged);
  }

  final ThemeService _themeService;

  /// Load saved theme on app start
  Future<void> _onLoadTheme(LoadTheme event, Emitter<ThemeState> emit) async {
    final ThemeMode savedThemeMode = _themeService.getThemeMode();

    // Get current system brightness
    final Brightness systemBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;

    emit(state.copyWith(
      themeMode: savedThemeMode,
      currentBrightness: systemBrightness,
    ));
  }

  /// Toggle between light and dark themes
  Future<void> _onToggleTheme(
      ToggleTheme event, Emitter<ThemeState> emit) async {
    ThemeMode newThemeMode;

    // If currently in system mode, switch to the opposite of current brightness
    if (state.themeMode == ThemeMode.system) {
      newThemeMode = state.currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    } else {
      // Toggle between explicit light and dark
      newThemeMode =
          state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    }

    await _themeService.setThemeMode(newThemeMode);

    emit(state.copyWith(
      themeMode: newThemeMode,
    ));
  }

  /// Set specific theme mode
  Future<void> _onSetThemeMode(
      SetThemeMode event, Emitter<ThemeState> emit) async {
    await _themeService.setThemeMode(event.themeMode);

    emit(state.copyWith(
      themeMode: event.themeMode,
    ));
  }

  /// Update when system theme changes (for ThemeMode.system)
  void _onSystemThemeChanged(
      SystemThemeChanged event, Emitter<ThemeState> emit) {
    emit(state.copyWith(
      currentBrightness: event.systemBrightness,
    ));
  }
}
