import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

AppUser _user(String email) =>
    AppUser(uid: 'u', email: email, username: 'u', emailVerified: true);

void main() {
  test('@neonapps.co adresleri takım üyesidir (büyük/küçük harf fark etmez)', () {
    expect(_user('filiz@neonapps.co').isTeamMember, isTrue);
    expect(_user('Filiz@NeonApps.CO').isTeamMember, isTrue);
  });

  test('diğer adresler takım üyesi değildir', () {
    expect(_user('filiz@gmail.com').isTeamMember, isFalse);
    // Benzer ama farklı domain: yanlışlıkla eşleşmemeli
    expect(_user('filiz@fakeneonapps.co').isTeamMember, isFalse);
  });
}
