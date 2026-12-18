import 'package:banana_tree_community/core/errors/failure.dart';
import 'package:banana_tree_community/features/auth/domain/usecases/sign_in_with_email_link.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late SignInWithEmailLink signIn;

  setUp(() {
    repository = FakeAuthRepository();
    signIn = SignInWithEmailLink(repository);
  });

  test('boş link Firebase\'e gönderilmeden reddedilir', () async {
    await expectLater(
      signIn(email: 'filiz@neonapps.co', link: '   '),
      throwsA(isA<Failure>()),
    );
    expect(repository.lastEmailLinkSignIn, isNull);
  });

  test('e-posta ve link temizlenip iletilir', () async {
    await signIn(email: ' Filiz@NeonApps.co', link: ' https://x.test/a ');
    expect(repository.lastEmailLinkSignIn, {
      'email': 'filiz@neonapps.co',
      'link': 'https://x.test/a',
    });
  });
}
