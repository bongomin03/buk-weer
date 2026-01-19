import 'package:bloc_test/bloc_test.dart';
import 'package:buk_weer/core/services/theme_service.dart';
import 'package:buk_weer/presentation/blocs/theme_bloc/theme_bloc.dart';
import 'package:buk_weer/presentation/blocs/theme_bloc/theme_event.dart';
import 'package:buk_weer/presentation/blocs/theme_bloc/theme_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockThemeService extends Mock implements ThemeService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ThemeBloc themeBloc;
  late MockThemeService mockThemeService;

  setUpAll(() {
    registerFallbackValue(ThemeMode.system);
  });

  setUp(() {
    mockThemeService = MockThemeService();
    // Default mock behavior
    when(() => mockThemeService.getThemeMode()).thenReturn(ThemeMode.system);
    when(() => mockThemeService.setThemeMode(any()))
        .thenAnswer((_) async => true);

    themeBloc = ThemeBloc(mockThemeService);
  });

  tearDown(() {
    themeBloc.close();
  });

  group('ThemeBloc', () {
    test('initial state has ThemeMode.system', () {
      expect(themeBloc.state.themeMode, ThemeMode.system);
    });

    group('LoadTheme', () {
      blocTest<ThemeBloc, ThemeState>(
        'emits state with loaded theme mode',
        build: () {
          when(() => mockThemeService.getThemeMode())
              .thenReturn(ThemeMode.dark);
          return themeBloc;
        },
        act: (bloc) => bloc.add(const LoadTheme()),
        expect: () => [
          isA<ThemeState>()
              .having((s) => s.themeMode, 'themeMode', ThemeMode.dark),
        ],
      );
    });

    group('ToggleTheme', () {
      blocTest<ThemeBloc, ThemeState>(
        'toggles from system (assuming light system) to dark',
        build: () {
          // We need to simulate system brightness.
          // However, WidgetsBinding.instance.platformDispatcher.platformBrightness
          // is hard to mock directly without binding/tester override.
          // BUT, ThemeBloc reads brightness from WidgetsBinding in `_onLoadTheme`
          // BUT `_onToggleTheme` uses `state.currentBrightness`.
          // So we can assume `LoadTheme` ran or state was seeded.

          // If we seed the state with brightness:
          return themeBloc;
        },
        seed: () => const ThemeState(
          themeMode: ThemeMode.system,
          currentBrightness: Brightness.light,
        ),
        act: (bloc) => bloc.add(const ToggleTheme()),
        expect: () => [
          isA<ThemeState>()
              .having((s) => s.themeMode, 'themeMode', ThemeMode.dark),
        ],
        verify: (_) {
          verify(() => mockThemeService.setThemeMode(ThemeMode.dark)).called(1);
        },
      );

      blocTest<ThemeBloc, ThemeState>(
        'toggles from dark to light',
        build: () => themeBloc,
        seed: () => const ThemeState(
          themeMode: ThemeMode.dark,
          currentBrightness: Brightness
              .light, // doesn't matter for explicit toggle logic usually?
          // Logic: "newThemeMode = state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;"
        ),
        act: (bloc) => bloc.add(const ToggleTheme()),
        expect: () => [
          isA<ThemeState>()
              .having((s) => s.themeMode, 'themeMode', ThemeMode.light),
        ],
        verify: (_) {
          verify(() => mockThemeService.setThemeMode(ThemeMode.light))
              .called(1);
        },
      );
    });

    group('SetThemeMode', () {
      blocTest<ThemeBloc, ThemeState>(
        'emits state with specific theme mode',
        build: () => themeBloc,
        act: (bloc) => bloc.add(const SetThemeMode(ThemeMode.light)),
        expect: () => [
          isA<ThemeState>()
              .having((s) => s.themeMode, 'themeMode', ThemeMode.light),
        ],
        verify: (_) {
          verify(() => mockThemeService.setThemeMode(ThemeMode.light))
              .called(1);
        },
      );
    });
  });
}
