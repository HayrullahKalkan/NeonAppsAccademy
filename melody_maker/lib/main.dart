import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:melody_maker/app.dart';
import 'package:melody_maker/core/network/dio_client.dart';

import 'package:melody_maker/features/domain/entities/music.dart';

import 'package:melody_maker/features/data/datasources/music_remote_datasource.dart';

import 'package:melody_maker/features/data/repositories/music_repository_impl.dart';
import 'package:melody_maker/features/data/repositories/favorites_repository_impl.dart';

import 'package:melody_maker/features/domain/repositories/music_repository.dart';
import 'package:melody_maker/features/domain/repositories/favorites_repository.dart';

import 'package:melody_maker/features/presentation/cubit/music_cubit.dart';
import 'package:melody_maker/features/presentation/cubit/player_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final FavoritesRepository favoritesRepository =
      FavoritesRepositoryImpl();

  late final List<Music> initialFavorites;

  try {
    initialFavorites =
        await favoritesRepository.getFavorites();
  } catch (error) {
    debugPrint('Unable to load favorites: $error');

    runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,

        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Text(
                'Unable to load local data.\n'
                'Please restart the application.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );

    return;
  }

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FavoritesRepository>.value(
          value: favoritesRepository,
        ),

        RepositoryProvider<DioClient>(
          create: (_) => DioClient(),

          dispose: (client) {
            client.dio.close(force: true);
          },
        ),

        RepositoryProvider<MusicRemoteDataSource>(
          create: (context) => MusicRemoteDataSource(
            dio: context.read<DioClient>().dio,
          ),
        ),

        RepositoryProvider<MusicRepository>(
          create: (context) => MusicRepositoryImpl(
            remoteDataSource:
                context.read<MusicRemoteDataSource>(),
          ),
        ),
      ],

      child: MultiBlocProvider(
        providers: [
          BlocProvider<MusicCubit>(
            create: (context) => MusicCubit(
              repository:
                  context.read<MusicRepository>(),

              favoritesRepository:
                  context.read<FavoritesRepository>(),

              initialFavorites: initialFavorites,
            )..loadPopularTracks(),
          ),

          BlocProvider<PlayerCubit>(
            create: (_) => PlayerCubit(),
          ),
        ],

        child: const MelodyMakerApp(),
      ),
    ),
  );
}