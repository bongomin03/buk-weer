import 'package:bloc_test/bloc_test.dart';
import 'package:buk_weer/core/services/auth_services.dart';
import 'package:buk_weer/presentation/blocs/auth_bloc/auth_bloc.dart';
import 'package:buk_weer/presentation/blocs/auth_bloc/auth_event.dart';
import 'package:buk_weer/presentation/blocs/auth_bloc/auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthService extends Mock implements AuthService {}

class MockUserCredential extends Mock implements UserCredential {}

void main() {
  late AuthBloc authBloc;
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    authBloc = AuthBloc(mockAuthService);
  });

  tearDown(() {
    authBloc.close();
  });

  group('AuthBloc', () {
    test('initial state is AuthInitial', () {
      expect(authBloc.state, const AuthInitial());
    });

    group('SignUpRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthSuccess] when SignUpRequested succeeds',
        build: () {
          when(() => mockAuthService.signUpWithEmailPassword(
                  email: any(named: 'email'),
                  password: any(named: 'password'),
                  displayName: any(named: 'displayName')))
              .thenAnswer((_) async => MockUserCredential());
          return authBloc;
        },
        act: (bloc) => bloc.add(const SignUpRequested(
          email: 'test@example.com',
          password: 'password123',
          displayName: 'Test User',
        )),
        expect: () => [
          const AuthLoading(),
          const AuthSuccess(message: 'Account created successfully!'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthError] when SignUpRequested fails',
        build: () {
          when(() => mockAuthService.signUpWithEmailPassword(
                  email: any(named: 'email'),
                  password: any(named: 'password'),
                  displayName: any(named: 'displayName')))
              .thenThrow(Exception('Email already in use'));
          return authBloc;
        },
        act: (bloc) => bloc.add(const SignUpRequested(
          email: 'test@example.com',
          password: 'password123',
          displayName: 'Test User',
        )),
        expect: () => [
          const AuthLoading(),
          const AuthError('Email already in use'),
        ],
      );
    });

    group('SignInRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthSuccess] when SignInRequested succeeds',
        build: () {
          when(() => mockAuthService.signInWithEmailPassword(
                  email: any(named: 'email'), password: any(named: 'password')))
              .thenAnswer((_) async => MockUserCredential());
          return authBloc;
        },
        act: (bloc) => bloc.add(const SignInRequested(
          email: 'test@example.com',
          password: 'password123',
        )),
        expect: () => [
          const AuthLoading(),
          const AuthSuccess(message: 'Signed in successfully!'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthError] when SignInRequested fails',
        build: () {
          when(() => mockAuthService.signInWithEmailPassword(
                  email: any(named: 'email'), password: any(named: 'password')))
              .thenThrow(Exception('User not found'));
          return authBloc;
        },
        act: (bloc) => bloc.add(const SignInRequested(
          email: 'test@example.com',
          password: 'password123',
        )),
        expect: () => [
          const AuthLoading(),
          const AuthError('User not found'),
        ],
      );
    });

    group('SignOutRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits [AuthInitial] when SignOutRequested succeeds',
        build: () {
          when(() => mockAuthService.signOut()).thenAnswer((_) async {});
          return authBloc;
        },
        act: (bloc) => bloc.add(const SignOutRequested()),
        expect: () => [
          const AuthInitial(),
        ],
      );
    });

    group('GoogleSignInRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits [AuthLoading, AuthSuccess] when GoogleSignInRequested succeeds',
        build: () {
          when(() => mockAuthService.signInWithGoogle())
              .thenAnswer((_) async => MockUserCredential());
          return authBloc;
        },
        act: (bloc) => bloc.add(const GoogleSignInRequested()),
        expect: () => [
          const AuthLoading(),
          const AuthSuccess(message: 'Signed in with Google!'),
        ],
      );
    });
  });
}
