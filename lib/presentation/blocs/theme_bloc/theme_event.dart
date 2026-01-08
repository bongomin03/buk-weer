import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

// Load saved theme or system theme on app start
class LoadTheme extends ThemeEvent {
  const LoadTheme();
}

// Toggle between light and dark themes
class ToggleTheme extends ThemeEvent {
  const ToggleTheme();
}

// Set specific theme mode
class SetThemeMode extends ThemeEvent {
  const SetThemeMode(this.themeMode);
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

// Update when system theme changes (for ThemeMode.system)
class SystemThemeChanged extends ThemeEvent {
  const SystemThemeChanged(this.systemBrightness);
  final Brightness systemBrightness;

  @override
  List<Object?> get props => [systemBrightness];
}
