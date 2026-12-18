import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/constants/app_routes.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/pages/email_link_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/pages/splash_page.dart';
import '../features/auth/presentation/pages/verify_email_page.dart';
import '../features/developer/presentation/pages/developer_page.dart';
import '../features/explore/presentation/pages/explore_page.dart';
import '../features/mascot/domain/entities/mascot.dart';
import '../features/mascot/presentation/pages/mascot_detail_page.dart';
import '../features/mascot/presentation/pages/mascot_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/posts/presentation/pages/create_post_page.dart';
import '../features/posts/presentation/pages/feed_page.dart';
import '../features/posts/presentation/pages/post_detail_page.dart';
import '../features/profile/domain/entities/user_profile.dart';
import '../features/profile/presentation/pages/edit_profile_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import 'shell/app_shell.dart';

const _publicRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.emailLink,
};

GoRouter createRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _StreamListenable(authCubit.stream),
    redirect: (context, state) =>
        _redirect(authCubit.state.status, state.matchedLocation),
    routes: [
      // ── Auth ──
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.emailLink,
        builder: (context, state) => const EmailLinkPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailPage(),
      ),

      // ── Alt menülü ana bölüm: her sekme kendi navigator'ında yaşar ──
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.feed,
                builder: (context, state) => const FeedPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) => const ExplorePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => const NotificationsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) {
                  final uid = authCubit.state.user?.uid ?? '';
                  // Farklı hesapla girilirse eski profilin Cubit'i kalmasın.
                  return ProfilePage(key: ValueKey(uid), uid: uid);
                },
              ),
            ],
          ),
        ],
      ),

      // ── Tam ekran sayfalar (alt menünün üstüne açılır) ──
      GoRoute(
        path: AppRoutes.createPost,
        builder: (context, state) => const CreatePostPage(),
      ),
      GoRoute(
        path: AppRoutes.postDetailPattern,
        builder: (context, state) =>
            PostDetailPage(postId: state.pathParameters['postId']!),
      ),
      GoRoute(
        path: AppRoutes.userProfilePattern,
        builder: (context, state) =>
            ProfilePage(uid: state.pathParameters['uid']!),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        redirect: (context, state) =>
            state.extra is UserProfile ? null : AppRoutes.profile,
        builder: (context, state) =>
            EditProfilePage(profile: state.extra! as UserProfile),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),

      // ── Maskot ──
      GoRoute(
        path: AppRoutes.mascot,
        builder: (context, state) => const MascotPage(),
      ),
      GoRoute(
        path: AppRoutes.mascotDetail,
        redirect: (context, state) =>
            state.extra is Mascot ? null : AppRoutes.mascot,
        builder: (context, state) =>
            MascotDetailPage(mascot: state.extra! as Mascot),
      ),

      // ── Geliştirici araçları (release'te route hiç yok) ──
      if (AppConfig.showDeveloperTools)
        GoRoute(
          path: AppRoutes.developer,
          builder: (context, state) => const DeveloperPage(),
        ),
    ],
  );
}

String? _redirect(AuthStatus status, String location) => switch (status) {
  AuthStatus.unknown => location == AppRoutes.splash ? null : AppRoutes.splash,
  // Daring Duck: ilk ekran ve çıkıştan sonra dönülen ekran "account creation".
  AuthStatus.unauthenticated =>
    _publicRoutes.contains(location) ? null : AppRoutes.register,
  AuthStatus.unverified =>
    location == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail,
  AuthStatus.authenticated =>
    (_publicRoutes.contains(location) ||
            location == AppRoutes.splash ||
            location == AppRoutes.verifyEmail)
        ? AppRoutes.feed
        : null,
};

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
