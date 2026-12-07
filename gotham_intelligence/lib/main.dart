import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'app.dart';

import 'features/citizen/data/datasources/citizen_remote_data_source.dart';
import 'features/citizen/data/repositories/citizen_repository_impl.dart';
import 'features/citizen/domain/repositories/citizen_repository.dart';

void main() {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<http.Client>(
          create: (_) => http.Client(),
          dispose: (client) => client.close(),
        ),

        RepositoryProvider<CitizenRemoteDataSource>(
          create: (context) =>
              CitizenRemoteDataSourceImpl(client: context.read<http.Client>()),
        ),

        RepositoryProvider<CitizenRepository>(
          create: (context) => CitizenRepositoryImpl(
            remoteDataSource: context.read<CitizenRemoteDataSource>(),
          ),
        ),
      ],
      child: const GothamApp(),
    ),
  );
}
