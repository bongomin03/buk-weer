import 'package:buk_weer/core/services/auth_services.dart';
import 'package:buk_weer/core/services/theme_service.dart';
import 'package:buk_weer/data/datasources/firebase_hymn_datasource.dart';
import 'package:buk_weer/data/repositories/hymn_repository_impl.dart';
import 'package:buk_weer/domain/repositories/hymn_repository.dart';
import 'package:buk_weer/presentation/blocs/auth_bloc/auth_bloc.dart';
import 'package:buk_weer/presentation/blocs/hymn_bloc/hymn_bloc.dart';
import 'package:buk_weer/presentation/blocs/theme_bloc/theme_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DependencyInjection {
  static FirebaseAuth? _firebaseAuth;
  static FirebaseFirestore? _firebaseFirestore;
  static FirebaseHymnDataSource? _hymnDataSource;
  static HymnRepository? _hymnRepository;
  static AuthService? _authService;
  static SharedPreferences? _sharedPreferences;
  static ThemeService? _themeService;

  static FirebaseAuth get firebaseAuth {
    _firebaseAuth ??= FirebaseAuth.instance;
    return _firebaseAuth!;
  }

  static FirebaseFirestore get firebaseFirestore {
    _firebaseFirestore ??= FirebaseFirestore.instance;
    return _firebaseFirestore!;
  }

  static FirebaseHymnDataSource get hymnDataSource {
    _hymnDataSource ??= FirebaseHymnDataSource(
      firestore: firebaseFirestore,
      auth: firebaseAuth,
    );
    return _hymnDataSource!;
  }

  static HymnRepository get hymnRepository {
    _hymnRepository ??= HymnRepositoryImpl(hymnDataSource);
    return _hymnRepository!;
  }

  static AuthService get authService {
    _authService ??= AuthService();
    return _authService!;
  }

  static Future<SharedPreferences> get sharedPreferences async {
    _sharedPreferences ??= await SharedPreferences.getInstance();
    return _sharedPreferences!;
  }

  static Future<ThemeService> get themeService async {
    if (_themeService == null) {
      final prefs = await sharedPreferences;
      _themeService = ThemeService(prefs);
    }
    return _themeService!;
  }

  static HymnBloc createHymnBloc() {
    return HymnBloc(hymnRepository);
  }

  static AuthBloc createAuthBloc() {
    return AuthBloc(authService);
  }

  static Future<ThemeBloc> createThemeBloc() async {
    final service = await themeService;
    return ThemeBloc(service);
  }

  static void reset() {
    _firebaseAuth = null;
    _firebaseFirestore = null;
    _hymnDataSource = null;
    _hymnRepository = null;
    _authService = null;
    _sharedPreferences = null;
    _themeService = null;
  }
}
