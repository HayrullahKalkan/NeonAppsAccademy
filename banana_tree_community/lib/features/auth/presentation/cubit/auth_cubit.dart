import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/watch_auth_state.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required WatchAuthState watchAuthState,
    required LogoutUser logoutUser,
  }) : _logoutUser = logoutUser,
       super(const AuthState.unknown()) {
    _subscription = watchAuthState().listen(
      _onUserChanged,
      onError: (_) => emit(const AuthState.unauthenticated()),
    );
  }

  /// Usecase'leri tek satırda kurmak için kolaylık sağlar.
  factory AuthCubit.of(AuthRepository repository) => AuthCubit(
    watchAuthState: WatchAuthState(repository),
    logoutUser: LogoutUser(repository),
  );

  final LogoutUser _logoutUser;
  late final StreamSubscription<AppUser?> _subscription;

  void _onUserChanged(AppUser? user) {
    if (user == null) {
      emit(const AuthState.unauthenticated());
    } else if (!user.emailVerified) {
      emit(AuthState.unverified(user));
    } else {
      emit(AuthState.authenticated(user));
    }
  }

  Future<void> logout() async {
    try {
      await _logoutUser();
    } catch (_) {
      // Çıkış başarısız olsa bile stream durumu doğru tutar.
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
