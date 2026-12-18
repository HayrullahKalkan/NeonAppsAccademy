import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:banana_tree_community/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late AuthCubit cubit;

  const unverifiedUser = AppUser(
    uid: 'uid-1',
    email: 'filiz@gmail.com',
    username: 'filiz',
    emailVerified: false,
  );

  setUp(() {
    repository = FakeAuthRepository();
    cubit = AuthCubit.of(repository);
  });

  tearDown(() => cubit.close());

  test('başlangıç durumu unknown', () {
    expect(cubit.state, const AuthState.unknown());
  });

  test('oturum akışını doğru durumlara çevirir', () async {
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder([
        const AuthState.unauthenticated(),
        const AuthState.unverified(unverifiedUser),
        const AuthState.authenticated(FakeAuthRepository.testUser),
      ]),
    );

    repository.authController
      ..add(null)
      ..add(unverifiedUser)
      ..add(FakeAuthRepository.testUser);

    await expectation;
  });

  test('stream hata verirse kullanıcıyı çıkış yapmış sayar', () async {
    final expectation = expectLater(
      cubit.stream,
      emits(const AuthState.unauthenticated()),
    );
    repository.authController.addError(Exception('bağlantı yok'));
    await expectation;
  });
}
