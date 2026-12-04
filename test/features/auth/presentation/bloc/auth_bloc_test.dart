import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:user_feedback_app/core/errors/failures.dart';
import 'package:user_feedback_app/features/auth/domain/entities/auth_user.dart';
import 'package:user_feedback_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:user_feedback_app/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:user_feedback_app/features/auth/domain/usecases/sign_out.dart';
import 'package:user_feedback_app/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:user_feedback_app/features/auth/presentation/bloc/auth_bloc.dart';

class _MockSignInWithGoogle extends Mock implements SignInWithGoogle {}

class _MockSignOut extends Mock implements SignOut {}

class _MockWatchAuthState extends Mock implements WatchAuthState {}

class _MockGetCurrentUser extends Mock implements GetCurrentUser {}

void main() {
  late _MockSignInWithGoogle signInWithGoogle;
  late _MockSignOut signOut;
  late _MockWatchAuthState watchAuthState;
  late _MockGetCurrentUser getCurrentUser;
  late StreamController<AuthUser?> authStreamController;

  const testUser = AuthUser(
    uid: 'uid-123',
    email: 'owner@example.com',
    displayName: 'Device Owner',
  );

  setUp(() {
    signInWithGoogle = _MockSignInWithGoogle();
    signOut = _MockSignOut();
    watchAuthState = _MockWatchAuthState();
    getCurrentUser = _MockGetCurrentUser();
    authStreamController = StreamController<AuthUser?>.broadcast();

    when(() => watchAuthState()).thenAnswer((_) => authStreamController.stream);
  });

  tearDown(() async {
    await authStreamController.close();
  });

  AuthBloc buildBloc() => AuthBloc(
    signInWithGoogle: signInWithGoogle,
    signOut: signOut,
    watchAuthState: watchAuthState,
    getCurrentUser: getCurrentUser,
  );

  group('AuthBloc', () {
    test('initial state is AuthInitial', () {
      final bloc = buildBloc();
      expect(bloc.state, const AuthInitial());
      bloc.close();
    });

    blocTest<AuthBloc, AuthState>(
      'emits [Authenticated] when AuthStarted finds a current user',
      setUp: () => when(() => getCurrentUser()).thenReturn(testUser),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthStarted()),
      expect: () => [const Authenticated(testUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Unauthenticated] when AuthStarted finds no user',
      setUp: () => when(() => getCurrentUser()).thenReturn(null),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthStarted()),
      expect: () => [const Unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] on successful Google sign-in',
      setUp: () => when(
        () => signInWithGoogle(),
      ).thenAnswer((_) async => right(testUser)),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSignInRequested()),
      expect: () => [const AuthLoading(), const Authenticated(testUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] when user cancels Google sign-in',
      setUp: () => when(() => signInWithGoogle()).thenAnswer(
        (_) async => left(
          const AuthFailure('Cancelled', code: 'cancelled', isCancelled: true),
        ),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSignInRequested()),
      expect: () => [const AuthLoading(), const Unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailureState] when Google sign-in fails',
      setUp: () => when(
        () => signInWithGoogle(),
      ).thenAnswer((_) async => left(const AuthFailure('Network error'))),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSignInRequested()),
      expect: () => [
        const AuthLoading(),
        const AuthFailureState('Network error'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Unauthenticated] on successful sign-out',
      setUp: () => when(() => signOut()).thenAnswer((_) async => right(null)),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSignOutRequested()),
      expect: () => [const AuthLoading(), const Unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'reacts to authStateChanges stream updates',
      setUp: () => when(() => getCurrentUser()).thenReturn(null),
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await Future<void>.delayed(Duration.zero);
        authStreamController.add(testUser);
      },
      expect: () => [const Unauthenticated(), const Authenticated(testUser)],
    );
  });
}
