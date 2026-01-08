import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ThemeState extends Equatable {
  const ThemeState({
    required this.themeMode,
    required this.currentBrightness,
  });

  // Initial state - defaults to system theme
  factory ThemeState.initial() {
    return const ThemeState(
      themeMode: ThemeMode.system,
      currentBrightness: Brightness.dark,
    );
  }
  final ThemeMode themeMode;
  final Brightness currentBrightness;

  ThemeState copyWith({
    ThemeMode? themeMode,
    Brightness? currentBrightness,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      currentBrightness: currentBrightness ?? this.currentBrightness,
    );
  }

  // Helper to determine if currently using dark theme
  bool get isDarkMode {
    if (themeMode == ThemeMode.dark) {
      return true;
    }
    if (themeMode == ThemeMode.light) {
      return false;
    }
    // For system mode, use current brightness
    return currentBrightness == Brightness.dark;
  }

  @override
  List<Object?> get props => [themeMode, currentBrightness];
}
