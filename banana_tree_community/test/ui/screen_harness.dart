import 'package:banana_tree_community/core/crash/crash_reporter.dart';
import 'package:banana_tree_community/core/theme/app_theme.dart';
import 'package:banana_tree_community/features/auth/domain/repositories/auth_repository.dart';
import 'package:banana_tree_community/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:banana_tree_community/features/comments/domain/repositories/comment_repository.dart';
import 'package:banana_tree_community/features/home_banner/domain/repositories/home_banner_repository.dart';
import 'package:banana_tree_community/features/mascot/domain/repositories/mascot_repository.dart';
import 'package:banana_tree_community/features/notifications/domain/repositories/notification_repository.dart';
import 'package:banana_tree_community/features/notifications/domain/usecases/mark_inbox_read.dart';
import 'package:banana_tree_community/features/notifications/domain/usecases/watch_inbox.dart';
import 'package:banana_tree_community/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:banana_tree_community/features/posts/domain/repositories/post_repository.dart';
import 'package:banana_tree_community/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/fake_post_repository.dart';
import '../helpers/fake_profile_repository.dart';
import '../helpers/fake_ui_repositories.dart';

/// Ekranın çizileceği cihaz koşulları.
class ScreenCondition {
  const ScreenCondition(
    this.name,
    this.size, {
    this.textScale = 1,
    this.keyboardHeight = 0,
  });

  final String name;
  final Size size;
  final double textScale;
  final double keyboardHeight;

  @override
  String toString() => name;
}

/// Her ekran bu koşulların hepsinde çizilir.
const screenConditions = [
  // Piyasadaki en dar yaygın Android ekranlarından biri.
  ScreenCondition('küçük telefon 320x568', Size(320, 568)),
  // Erişilebilirlik ayarlarında büyütülmüş yazı.
  ScreenCondition(
    'normal telefon, yazı %130',
    Size(393, 852),
    textScale: 1.3,
  ),
  ScreenCondition(
    'küçük telefon, yazı %130',
    Size(360, 640),
    textScale: 1.3,
  ),
  // Klavye açıkken form ve yorum ekranları.
  ScreenCondition(
    'klavye açık',
    Size(360, 640),
    keyboardHeight: 280,
  ),
];

/// Sahte depolar; testler içlerine veri koyar.
class FakeRepositories {
  final auth = FakeAuthRepository();
  final posts = FakePostRepository();
  final profiles = FakeProfileRepository();
  final comments = FakeCommentRepository();
  final banner = FakeHomeBannerRepository();
  final mascots = FakeMascotRepository();
  final notifications = FakeNotificationRepository();
}

class _NoopCrashReporter implements CrashReporter {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// [page]'i uygulamanın teması ve sahte depolarla çizer, sonra hiçbir
/// yerleşim hatası (overflow vb.) olmadığını doğrular.
Future<void> expectCleanLayout(
  WidgetTester tester,
  ScreenCondition condition,
  Widget page, {
  FakeRepositories? repositories,
  bool signedIn = true,
}) async {
  final repos = repositories ?? FakeRepositories();

  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = condition.size;
  tester.view.viewInsets = FakeViewPadding(bottom: condition.keyboardHeight);
  // Telefonların çentik / durum çubuğu ve gezinme çubuğu boşlukları:
  // SafeArea eksikse içerik bunların altına girer.
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
  addTearDown(tester.view.reset);

  final authCubit = AuthCubit.of(repos.auth);
  final notificationsCubit = NotificationsCubit(
    watchInbox: WatchInbox(repos.notifications),
    markInboxRead: MarkInboxRead(repos.notifications),
  );
  addTearDown(authCubit.close);
  addTearDown(notificationsCubit.close);

  // Sayfalar oturumdaki kullanıcıyı ilk çizimde okur: önce oturumu aç.
  await tester.pumpWidget(const SizedBox());
  repos.auth.authController.add(signedIn ? FakeAuthRepository.testUser : null);
  await tester.pump();

  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CrashReporter>.value(value: _NoopCrashReporter()),
        RepositoryProvider<AuthRepository>.value(value: repos.auth),
        RepositoryProvider<PostRepository>.value(value: repos.posts),
        RepositoryProvider<ProfileRepository>.value(value: repos.profiles),
        RepositoryProvider<CommentRepository>.value(value: repos.comments),
        RepositoryProvider<HomeBannerRepository>.value(value: repos.banner),
        RepositoryProvider<MascotRepository>.value(value: repos.mascots),
        RepositoryProvider<NotificationRepository>.value(
          value: repos.notifications,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: notificationsCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(condition.textScale)),
            child: child!,
          ),
          home: page,
        ),
      ),
    ),
  );

  // Akışlar (Stream.value) ve ilk animasyon kareleri.
  // pumpAndSettle kullanmıyoruz: yükleniyor göstergeleri sonsuz döner.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));

  expect(
    tester.takeException(),
    isNull,
    reason: '${page.runtimeType} — $condition',
  );

  // Ekranı kaldır: Cubit'ler kapansın, bekleyen zamanlayıcı kalmasın.
  await tester.pumpWidget(const SizedBox());
}
