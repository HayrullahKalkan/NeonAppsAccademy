import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/crash/crash_reporter.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/comments/domain/repositories/comment_repository.dart';
import '../features/home_banner/domain/repositories/home_banner_repository.dart';
import '../features/mascot/domain/repositories/mascot_repository.dart';
import '../features/notifications/domain/repositories/notification_repository.dart';
import '../features/notifications/domain/usecases/mark_inbox_read.dart';
import '../features/notifications/domain/usecases/watch_inbox.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/posts/domain/repositories/post_repository.dart';
import '../features/profile/domain/repositories/profile_repository.dart';
import 'notification_coordinator.dart';
import 'router.dart';

class BananaTreeApp extends StatefulWidget {
  const BananaTreeApp({
    super.key,
    required this.crashReporter,
    required this.authRepository,
    required this.postRepository,
    required this.commentRepository,
    required this.mascotRepository,
    required this.homeBannerRepository,
    required this.notificationRepository,
    required this.profileRepository,
  });

  final CrashReporter crashReporter;
  final AuthRepository authRepository;
  final PostRepository postRepository;
  final CommentRepository commentRepository;
  final MascotRepository mascotRepository;
  final HomeBannerRepository homeBannerRepository;
  final NotificationRepository notificationRepository;
  final ProfileRepository profileRepository;

  @override
  State<BananaTreeApp> createState() => _BananaTreeAppState();
}

class _BananaTreeAppState extends State<BananaTreeApp> {
  late final AuthCubit _authCubit = AuthCubit.of(widget.authRepository);

  /// Bildirim kutusu uygulama boyunca yaşar: alt menüdeki rozet, oturum
  /// açılmadan önce gelen bildirimi de gösterebilsin.
  late final NotificationsCubit _notificationsCubit = NotificationsCubit(
    watchInbox: WatchInbox(widget.notificationRepository),
    markInboxRead: MarkInboxRead(widget.notificationRepository),
  );
  late final GoRouter _router = createRouter(_authCubit);

  /// Sayfa değişse bile SnackBar gösterebilmek için uygulama düzeyinde messenger.
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  late final StreamSubscription<AuthState> _authSubscription;

  /// Etheria: bildirim kaydı ve bildirime dokununca yönlendirme.
  late final NotificationCoordinator _notifications = NotificationCoordinator(
    authCubit: _authCubit,
    router: _router,
    repository: widget.notificationRepository,
  );
  AuthStatus _previousStatus = AuthStatus.unknown;

  @override
  void initState() {
    super.initState();
    _authSubscription = _authCubit.stream.listen(_onAuthChanged);
    _notifications.start();
  }

  void _onAuthChanged(AuthState state) {
    // Crashlytics: raporları uid ile eşleştir. E-posta ya da kullanıcı adı GİTMEZ.
    widget.crashReporter.setUserId(state.user?.uid);

    // Daring Duck: girişten sonra "Login Successful".
    // unknown → authenticated, uygulama açılışında oturumun geri yüklenmesidir;
    // gerçek bir giriş değil, bu yüzden o durumda mesaj göstermiyoruz.
    final user = state.user;
    final justLoggedIn =
        state.status == AuthStatus.authenticated &&
        (_previousStatus == AuthStatus.unauthenticated ||
            _previousStatus == AuthStatus.unverified);
    if (justLoggedIn && user != null) {
      final role = user.isTeamMember ? ' · NeonApps takım üyesi' : '';
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('Login Successful · Hoş geldin, ${user.username}$role'),
        ),
      );
    }
    _previousStatus = state.status;
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _notifications.dispose();
    _router.dispose();
    _notificationsCubit.close();
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CrashReporter>.value(value: widget.crashReporter),
        RepositoryProvider<AuthRepository>.value(value: widget.authRepository),
        RepositoryProvider<PostRepository>.value(value: widget.postRepository),
        RepositoryProvider<CommentRepository>.value(
          value: widget.commentRepository,
        ),
        RepositoryProvider<MascotRepository>.value(
          value: widget.mascotRepository,
        ),
        RepositoryProvider<HomeBannerRepository>.value(
          value: widget.homeBannerRepository,
        ),
        RepositoryProvider<NotificationRepository>.value(
          value: widget.notificationRepository,
        ),
        RepositoryProvider<ProfileRepository>.value(
          value: widget.profileRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authCubit),
          BlocProvider.value(value: _notificationsCubit),
        ],
        child: MaterialApp.router(
          title: 'Banana Tree Community',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          scaffoldMessengerKey: _messengerKey,
          routerConfig: _router,
        ),
      ),
    );
  }
}
