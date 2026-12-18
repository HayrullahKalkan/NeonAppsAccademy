import 'package:banana_tree_community/core/errors/failure.dart';
import 'package:banana_tree_community/features/profile/domain/entities/profile_limits.dart';
import 'package:banana_tree_community/features/profile/domain/entities/user_profile.dart';
import 'package:banana_tree_community/features/profile/domain/usecases/search_users.dart';
import 'package:banana_tree_community/features/profile/domain/usecases/update_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_profile_repository.dart';

void main() {
  late FakeProfileRepository repository;
  late UpdateProfile updateProfile;

  setUp(() {
    repository = FakeProfileRepository();
    updateProfile = UpdateProfile(repository);
  });

  Future<void> update({
    String username = 'filiz',
    String displayName = '',
    String bio = '',
  }) => updateProfile(
    uid: 'uid-1',
    currentUsername: 'filiz',
    username: username,
    displayName: displayName,
    bio: bio,
  );

  group('UpdateProfile', () {
    test('alanları temizler; boş görünen ad ve biyografi null olur', () async {
      await update(username: '  Yeni_Ad ', displayName: '   ', bio: ' ');
      expect(repository.updateCalls.single, {
        'uid': 'uid-1',
        'currentUsername': 'filiz',
        'username': 'yeni_ad',
        'displayName': null,
        'bio': null,
      });
    });

    test('geçersiz kullanıcı adını reddeder, depoya gitmez', () async {
      await expectLater(update(username: 'a'), throwsA(isA<Failure>()));
      await expectLater(update(username: 'boş luk'), throwsA(isA<Failure>()));
      expect(repository.updateCalls, isEmpty);
    });

    test('sınırı aşan biyografi ve görünen adı reddeder', () async {
      final longBio = 'a' * (ProfileLimits.bioMaxLength + 1);
      final longName = 'a' * (ProfileLimits.displayNameMaxLength + 1);
      await expectLater(update(bio: longBio), throwsA(isA<Failure>()));
      await expectLater(update(displayName: longName), throwsA(isA<Failure>()));
      expect(repository.updateCalls, isEmpty);
    });

    test('sınırdaki değerleri kabul eder', () async {
      await update(
        bio: 'a' * ProfileLimits.bioMaxLength,
        displayName: 'a' * ProfileLimits.displayNameMaxLength,
      );
      expect(repository.updateCalls, hasLength(1));
    });
  });

  group('SearchUsers', () {
    test('sorguyu küçük harfe çevirir ve baştaki @ işaretini atar', () async {
      await SearchUsers(repository)('  @Fi ');
      expect(repository.searchCalls, ['fi']);
    });

    test('boş sorguda depoya gitmeden boş liste döner', () async {
      expect(await SearchUsers(repository)('   '), isEmpty);
      expect(repository.searchCalls, isEmpty);
    });
  });

  group('UserProfile.nameToShow', () {
    test('görünen ad varsa onu, yoksa kullanıcı adını gösterir', () {
      expect(
        const UserProfile(uid: 'u', username: 'filiz', displayName: 'Filiz').nameToShow,
        'Filiz',
      );
      expect(
        const UserProfile(uid: 'u', username: 'filiz', displayName: '  ').nameToShow,
        'filiz',
      );
      expect(const UserProfile(uid: 'u', username: 'filiz').nameToShow, 'filiz');
    });
  });
}
