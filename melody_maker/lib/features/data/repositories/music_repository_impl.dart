import 'package:dio/dio.dart';
import 'package:melody_maker/core/network/network_exception.dart';
import 'package:melody_maker/features/data/datasources/music_remote_datasource.dart';
import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/domain/repositories/music_repository.dart';

class MusicRepositoryImpl implements MusicRepository {
  final MusicRemoteDataSource _remoteDataSource;

  const MusicRepositoryImpl({required MusicRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<List<Music>> getPopularTracks() {
    return _execute(() async {
      final models = await _remoteDataSource.getPopularTracks();

      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<List<Music>> searchTracks(String query) {
    return _execute(() async {
      final models = await _remoteDataSource.searchTracks(query);

      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<Music> getTrackDetail(int id) {
    return _execute(() async {
      final model = await _remoteDataSource.getTrackDetail(id);

      return model.toEntity();
    });
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on DioException catch (error) {
      throw NetworkException.fromDioException(error);
    } on FormatException {
      throw const NetworkException(
        message: 'Invalid data received from the server.',
      );
    } on TypeError {
      throw const NetworkException(message: 'Unexpected data format.');
    }
  }

  @override
  void cancelSearch() {
    _remoteDataSource.cancelSearch();
  }
}
