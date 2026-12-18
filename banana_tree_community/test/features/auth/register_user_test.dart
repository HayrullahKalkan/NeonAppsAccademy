import 'package:banana_tree_community/core/errors/failure.dart';
import 'package:banana_tree_community/features/auth/domain/usecases/register_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late RegisterUser registerUser;

  setUp(() {
    repository = FakeAuthRepository();
    registerUser = RegisterUser(repository);
  });

  Future<void> register({
    String email = 'filiz@neonapps.co',
    String password = 'secret123',
    String? confirmation,
    String username = 'filiz',
  }) => registerUser(
    email: email,
    password: password,
    passwordConfirmation: confirmation ?? password,
    username: username,
  );

  test('geçerli bilgiler temizlenip repository\'ye iletilir', () async {
    await register(email: '  Filiz@NeonApps.co ', username: ' Filiz ');

    expect(repository.lastRegister, {
      'email': 'filiz@neonapps.co',
      'password': 'secret123',
      'username': 'filiz',
    });
  });

  test('şifre ile şifre tekrarı farklıysa Failure fırlatır', () async {
    await expectLater(
      register(confirmation: 'baska123'),
      throwsA(isA<Failure>()),
    );
    expect(repository.lastRegister, isNull); // Firebase'e hiç gidilmedi
  });

  test('geçersiz e-posta biçimini reddeder', () async {
    await expectLater(register(email: 'filiz@'), throwsA(isA<Failure>()));
    await expectLater(register(email: 'filiz neon@a.co'), throwsA(isA<Failure>()));
  });

  test('kurala uymayan kullanıcı adını reddeder', () async {
    await expectLater(register(username: 'ab'), throwsA(isA<Failure>()));
    await expectLater(register(username: 'ali veli'), throwsA(isA<Failure>()));
  });

  test('6 karakterden kısa şifreyi reddeder', () async {
    await expectLater(register(password: '12345'), throwsA(isA<Failure>()));
  });

  test('neonapps.co dışındaki adresler de kayıt olabilir (karar 1A)', () async {
    await register(email: 'filiz@gmail.com');
    expect(repository.lastRegister?['email'], 'filiz@gmail.com');
  });
}
