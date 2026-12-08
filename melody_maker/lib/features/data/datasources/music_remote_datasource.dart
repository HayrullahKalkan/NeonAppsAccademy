import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:melody_maker/core/constants/api_constants.dart';
import 'package:melody_maker/core/network/network_exception.dart';
import 'package:melody_maker/features/data/models/music_model.dart';

class MusicRemoteDataSource {
  final Dio _dio;

  CancelToken? _searchCancelToken;

  MusicRemoteDataSource({required Dio dio}) : _dio = dio;

  Future<List<MusicModel>> getPopularTracks() async {
    final json = await _getJson(
      ApiConstants.popularTracks,
      queryParameters: {'limit': 30},
    );

    return _parseTracks(json);
  }

  Future<List<MusicModel>> searchTracks(String query) async {
    cancelSearch();

    final token = CancelToken();

    _searchCancelToken = token;

    try {
      final json = await _getJson(
        ApiConstants.search,
        queryParameters: {'q': query, 'limit': 30},
        cancelToken: token,
      );

      return _parseTracks(json);
    } finally {
      if (identical(_searchCancelToken, token)) {
        _searchCancelToken = null;
      }
    }
  }

  void cancelSearch() {
    _searchCancelToken?.cancel('Search cancelled');

    _searchCancelToken = null;
  }

  Future<MusicModel> getTrackDetail(int id) async {
    final json = await _getJson(ApiConstants.trackDetail(id));

    return MusicModel.fromJson(json);
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );

    final data = response.data;

    final decoded = data is String ? jsonDecode(data) : data;

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid API response.');
    }

    if (decoded['error'] != null) {
      throw const NetworkException(
        message: 'The music service returned an error.',
      );
    }

    return decoded;
  }

  List<MusicModel> _parseTracks(Map<String, dynamic> json) {
    final data = json['data'];

    if (data is! List) {
      throw const FormatException('Invalid track list.');
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid track data.');
      }

      return MusicModel.fromJson(item);
    }).toList();
  }
}
