import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/brand_logo.dart';
import '../../../home_banner/domain/repositories/home_banner_repository.dart';
import '../../../home_banner/presentation/cubit/home_banner_cubit.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/feed_cubit.dart';
import '../widgets/feed_body.dart';

/// Ana sayfa sekmesi. Sayfa sadece Cubit'leri kurar ve ekranı birleştirir;
/// içerik FeedBody'de.
class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => FeedCubit.of(context.read<PostRepository>()),
        ),
        // Eurovision görevi: Remote Config'ten gelen banner
        BlocProvider(
          create: (context) =>
              HomeBannerCubit.of(context.read<HomeBannerRepository>()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const BrandLogo()),
        body: const FeedBody(),
      ),
    );
  }
}
