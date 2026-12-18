part of 'auth_cubit.dart';

enum AuthStatus { unknown, unauthenticated, unverified, authenticated }

class AuthState extends Equatable {
  const AuthState._({required this.status, this.user});

  const AuthState.unknown() : this._(status: AuthStatus.unknown);
  const AuthState.unauthenticated()
    : this._(status: AuthStatus.unauthenticated);
  const AuthState.unverified(AppUser user)
    : this._(status: AuthStatus.unverified, user: user);
  const AuthState.authenticated(AppUser user)
    : this._(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}
