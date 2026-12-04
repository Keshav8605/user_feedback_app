import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/watch_auth_state.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Manages Firebase Google Sign-In state for the authenticated device owner.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// Creates an [AuthBloc].
  AuthBloc({
    required SignInWithGoogle signInWithGoogle,
    required SignOut signOut,
    required WatchAuthState watchAuthState,
    required GetCurrentUser getCurrentUser,
  }) : _signInWithGoogle = signInWithGoogle,
       _signOut = signOut,
       _watchAuthState = watchAuthState,
       _getCurrentUser = getCurrentUser,
       super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthUserChanged>(_onUserChanged);
  }

  final SignInWithGoogle _signInWithGoogle;
  final SignOut _signOut;
  final WatchAuthState _watchAuthState;
  final GetCurrentUser _getCurrentUser;

  StreamSubscription<AuthUser?>? _authSubscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final current = _getCurrentUser();
    emit(current != null ? Authenticated(current) : const Unauthenticated());

    await _authSubscription?.cancel();
    _authSubscription = _watchAuthState().listen(
      (user) => add(AuthUserChanged(user)),
    );
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _signInWithGoogle();
    result.fold((failure) {
      if (failure is AuthFailure && failure.isCancelled) {
        emit(const Unauthenticated());
      } else {
        emit(AuthFailureState(failure.message));
      }
    }, (user) => emit(Authenticated(user)));
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _signOut();
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (_) => emit(const Unauthenticated()),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;
    if (user != null) {
      emit(Authenticated(user));
    } else if (state is! AuthLoading && state is! AuthFailureState) {
      emit(const Unauthenticated());
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    return super.close();
  }
}
