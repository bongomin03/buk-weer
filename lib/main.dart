import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/dependency_injection.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/responsive_utils.dart';
import 'data/services/sync_manager.dart';
import 'firebase_options.dart';
import 'presentation/blocs/theme_bloc/theme_bloc.dart';
import 'presentation/blocs/theme_bloc/theme_event.dart';
import 'presentation/blocs/theme_bloc/theme_state.dart';
import 'presentation/screens/auth/auth_screen.dart';
import 'presentation/screens/home/home_screen.dart'; // For routeObserver
import 'presentation/screens/navigation/main_navigation_screen.dart';

void main() async {
  // Wrap entire app in error zone for production crash prevention
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Set up Flutter error handling for production
    FlutterError.onError = (FlutterErrorDetails details) {
      if (kReleaseMode) {
        // In release mode, log errors silently
        FlutterError.presentError(details);
      } else {
        // In debug mode, show full error
        FlutterError.dumpErrorToConsole(details);
      }
    };

    // Initialize Firebase with error handling
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint('Firebase initialization error: $e');
    }

    // Enable Firestore offline persistence
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (e) {
      debugPrint('Firestore settings error: $e');
    }

    // Initialize SyncManager with operation executor
    try {
      SyncManager().initialize(
        operationExecutor: (operation) async {
          await DependencyInjection.hymnDataSource
              .executePendingOperation(operation);
        },
      );
    } catch (e) {
      debugPrint('SyncManager initialization error: $e');
    }

    // Initialize ThemeBloc - this is required, so we must handle failure gracefully
    late ThemeBloc themeBloc;
    try {
      themeBloc = await DependencyInjection.createThemeBloc();
    } catch (e) {
      debugPrint('ThemeBloc initialization error: $e');
      // Show error screen if critical initialization fails
      runApp(const _InitializationErrorApp());
      return;
    }

    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF1A2332),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // Lock orientation to portrait
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    runApp(BukWeerApp(themeBloc: themeBloc));
  }, (Object error, StackTrace stackTrace) {
    // Global error handler for uncaught async errors
    if (kReleaseMode) {
      debugPrint('Uncaught error: $error');
    } else {
      debugPrint('Uncaught error: $error\n$stackTrace');
    }
  });
}

/// Fallback app shown when initialization fails
class _InitializationErrorApp extends StatelessWidget {
  const _InitializationErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF111318),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.white54,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Unable to start app',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Please check your internet connection and restart the app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BukWeerApp extends StatefulWidget {
  const BukWeerApp({required this.themeBloc, super.key});

  final ThemeBloc themeBloc;

  @override
  State<BukWeerApp> createState() => _BukWeerAppState();
}

class _BukWeerAppState extends State<BukWeerApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Add observer to detect system theme changes
    WidgetsBinding.instance.addObserver(this);
    // Load saved theme on startup
    widget.themeBloc.add(const LoadTheme());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // Notify bloc when system theme changes
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    widget.themeBloc.add(SystemThemeChanged(brightness));
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: ResponsiveUtils.getDesignSize(),
      minTextAdapt: true,
      ensureScreenSize: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: widget.themeBloc),
            BlocProvider(
              create: (context) => DependencyInjection.createHymnBloc(),
            ),
            BlocProvider(
              create: (context) => DependencyInjection.createAuthBloc(),
            ),
          ],
          child: BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp(
                title: 'Buk Weer',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeState.themeMode,
                navigatorObservers: [
                  routeObserver
                ], // Register global route observer
                home: child,
                // Add error handling for widget building
                builder: (context, widget) {
                  // Handle any errors during widget building
                  ErrorWidget.builder = (FlutterErrorDetails details) {
                    if (kReleaseMode) {
                      // Show a friendly error message in release mode
                      return Container(
                        color: Colors.white,
                        child: const Center(
                          child: Text(
                            'Something went wrong.\nPlease restart the app.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      );
                    }
                    // Show full error in debug mode
                    return ErrorWidget(details.exception);
                  };
                  return widget ?? const SizedBox.shrink();
                },
              );
            },
          ),
        );
      },
      child: const AuthWrapper(),
    );
  }
}

/// Wrapper widget that handles authentication state with guest mode support
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FutureBuilder<bool>(
      future: _hasSkippedAuth(),
      builder: (context, skipSnapshot) {
        // Handle errors in future
        if (skipSnapshot.hasError) {
          return const AuthScreen();
        }

        if (skipSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppTheme.background(isDark),
            body: Center(
              child: CircularProgressIndicator(
                color: AppTheme.primary(isDark),
                strokeWidth: 3,
              ),
            ),
          );
        }

        // If user has chosen to skip auth, go straight to main screen
        if (skipSnapshot.data == true) {
          return const MainNavigationScreen();
        }

        // Otherwise, check Firebase auth state
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            // Handle stream errors gracefully
            if (snapshot.hasError) {
              return const AuthScreen();
            }

            // Show loading indicator while checking auth state
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                backgroundColor: AppTheme.background(isDark),
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primary(isDark),
                    strokeWidth: 3,
                  ),
                ),
              );
            }

            // If user is signed in, show main navigation
            if (snapshot.hasData) {
              return const MainNavigationScreen();
            }

            // If not signed in, show auth screen
            return const AuthScreen();
          },
        );
      },
    );
  }

  Future<bool> _hasSkippedAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('skip_auth') ?? false;
    } catch (e) {
      return false;
    }
  }
}
