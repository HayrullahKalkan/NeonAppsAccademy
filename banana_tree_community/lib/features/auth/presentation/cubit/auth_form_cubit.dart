import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/check_email_verified.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/register_user.dart';
import '../../domain/usecases/send_email_verification.dart';
import '../../domain/usecases/send_password_reset.dart';
import '../../domain/usecases/send_sign_in_link.dart';
import '../../domain/usecases/sign_in_with_email_link.dart';

part 'auth_form_state.dart';

class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit({
    required this._loginUser,
    required this._registerUser,
    required this._sendPasswordReset,
    required this._sendEmailVerification,
    required this._checkEmailVerified,
    required this._sendSignInLink,
    required this._signInWithEmailLink,
  }) : super(const AuthFormState());

  factory AuthFormCubit.of(AuthRepository repository) => AuthFormCubit(
    loginUser: LoginUser(repository),
    registerUser: RegisterUser(repository),
    sendPasswordReset: SendPasswordReset(repository),
    sendEmailVerification: SendEmailVerification(repository),
    checkEmailVerified: CheckEmailVerified(repository),
    sendSignInLink: SendSignInLink(repository),
    signInWithEmailLink: SignInWithEmailLink(repository),
  );

  final LoginUser _loginUser;
  final RegisterUser _registerUser;
  final SendPasswordReset _sendPasswordReset;
  final SendEmailVerification _sendEmailVerification;
  final CheckEmailVerified _checkEmailVerified;
  final SendSignInLink _sendSignInLink;
  final SignInWithEmailLink _signInWithEmailLink;

  Future<void> login({required String email, required String password}) =>
      _run(() => _loginUser(email: email, password: password));

  Future<void> register({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String username,
  }) => _run(
    () => _registerUser(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      username: username,
    ),
  );

  Future<void> resetPassword(String email) => _run(
    () => _sendPasswordReset(email),
    successMessage: 'Şifre sıfırlama bağlantısı e-postana gönderildi.',
  );

  Future<void> resendVerification() => _run(
    _sendEmailVerification.call,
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

  Future<void> sendSignInLink(String email) => _run(
    () => _sendSignInLink(email),
    successMessage:
        'Giriş linki gönderildi. Linki kopyalayıp aşağıdaki alana yapıştır.',
  );

  /// Başarılı olursa yönlendirmeyi router yapar (AuthCubit → authenticated).
  Future<void> signInWithEmailLink({
    required String email,
    required String link,
  }) => _run(() => _signInWithEmailLink(email: email, link: link));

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
