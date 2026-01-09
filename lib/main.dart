import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/dependency_injection.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/responsive_utils.dart';
import 'firebase_options.dart';
import 'presentation/blocs/theme_bloc/theme_bloc.dart';
import 'presentation/blocs/theme_bloc/theme_event.dart';
import 'presentation/blocs/theme_bloc/theme_state.dart';
import 'presentation/screens/auth/auth_screen.dart';
import 'presentation/screens/home/home_screen.dart'; // For routeObserver
import 'presentation/screens/navigation/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable Firestore offline persistence
  // This allows the app to cache data locally and sync when online
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Initialize ThemeBloc
  final themeBloc = await DependencyInjection.createThemeBloc();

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
