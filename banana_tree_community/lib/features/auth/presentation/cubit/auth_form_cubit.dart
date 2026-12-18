import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/check_email_verified.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/register_user.dart';
import '../../domain/usecases/send_email_verification.dart';
import '../../domain/usecases/send_password_reset.dart';

part 'auth_form_state.dart';

class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit({
    required LoginUser loginUser,
    required RegisterUser registerUser,
    required SendPasswordReset sendPasswordReset,
    required SendEmailVerification sendEmailVerification,
    required CheckEmailVerified checkEmailVerified,
  }) : _loginUser = loginUser,
       _registerUser = registerUser,
       _sendPasswordReset = sendPasswordReset,
       _sendEmailVerification = sendEmailVerification,
       _checkEmailVerified = checkEmailVerified,
       super(const AuthFormState());

  factory AuthFormCubit.of(AuthRepository repository) => AuthFormCubit(
    loginUser: LoginUser(repository),
    registerUser: RegisterUser(repository),
    sendPasswordReset: SendPasswordReset(repository),
    sendEmailVerification: SendEmailVerification(repository),
    checkEmailVerified: CheckEmailVerified(repository),
  );

  final LoginUser _loginUser;
  final RegisterUser _registerUser;
  final SendPasswordReset _sendPasswordReset;
  final SendEmailVerification _sendEmailVerification;
  final CheckEmailVerified _checkEmailVerified;

  Future<void> login({required String email, required String password}) =>
      _run(() => _loginUser(email: email, password: password));

  Future<void> register({
    required String email,
    required String password,
    required String username,
  }) => _run(
    () => _registerUser(email: email, password: password, username: username),
  );

  Future<void> resetPassword(String email) => _run(
    () => _sendPasswordReset(email),
    successMessage: 'Şifre sıfırlama bağlantısı e-postana gönderildi.',
  );

  Future<void> resendVerification() => _run(
    _sendEmailVerification,
    successMessage: 'Doğrulama e-postası tekrar gönderildi.',
  );

  Future<void> checkEmailVerified() => _run(() async {
    final verified = await _checkEmailVerified();
    if (!verified) {
      throw const Failure(
        'E-posta henüz doğrulanmamış. Gelen kutunu ve spam klasörünü kontrol et.',
      );
    }
  });

  /// Tüm işlemler için ortak akış: loading → success / failure
  Future<void> _run(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (state.isLoading) return; // çift tıklama koruması
    emit(const AuthFormState(status: FormStatus.loading));
    try {
      await action();
      if (isClosed) return;
      emit(AuthFormState(status: FormStatus.success, message: successMessage));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(AuthFormState(status: FormStatus.failure, message: e.message));
    }
  }
}
