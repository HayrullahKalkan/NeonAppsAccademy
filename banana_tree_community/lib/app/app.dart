import 'dart:async';

import 'package:banana_tree_community/features/home_banner/domain/repositories/home_banner_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/crash/crash_reporter.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/comments/domain/repositories/comment_repository.dart';
import '../features/mascot/domain/repositories/mascot_repository.dart';
import '../features/posts/domain/repositories/post_repository.dart';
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
  });

  final CrashReporter crashReporter;
  final AuthRepository authRepository;
  final PostRepository postRepository;
  final CommentRepository commentRepository;
  final MascotRepository mascotRepository;
  final HomeBannerRepository homeBannerRepository;

  @override
  State<BananaTreeApp> createState() => _BananaTreeAppState();
}

class _BananaTreeAppState extends State<BananaTreeApp> {
  late final AuthCubit _authCubit = AuthCubit.of(widget.authRepository);
  late final GoRouter _router = createRouter(_authCubit);
  late final StreamSubscription<AuthState> _crashUserSubscription;

  @override
  void initState() {
    super.initState();
    // Oturum değiştikçe çökme raporlarını kullanıcının uid'iyle eşleştir.
    // Sadece uid: e-posta ya da kullanıcı adı GÖNDERİLMEZ.
    _crashUserSubscription = _authCubit.stream.listen(
      (state) => widget.crashReporter.setUserId(state.user?.uid),
    );
  }

  @override
  void dispose() {
    _crashUserSubscription.cancel();
    _router.dispose();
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
      ],
      child: BlocProvider.value(
        value: _authCubit,
        child: MaterialApp.router(
          title: 'Banana Tree Community',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: _router,
        ),
      ),
    );
  }
}
