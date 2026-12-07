import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/citizen_model.dart';

abstract class CitizenRemoteDataSource {
  Future<CitizenModel> getCitizen(int id);
}

class CitizenRemoteDataSourceImpl implements CitizenRemoteDataSource {
  final http.Client client;

  const CitizenRemoteDataSourceImpl({required this.client});

  @override
  Future<CitizenModel> getCitizen(int id) async {
    final uri = Uri.parse(ApiConstants.citizenUrl(id));

    try {
      final response = await client
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw ServerException(
          message: 'failed to fetch citizen.',
          statusCode: response.statusCode,
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return CitizenModel.fromJson(json);
    } on TimeoutException {
      throw const NetworkException(message: 'Request timed out.');
    } on http.ClientException {
      throw const NetworkException(message: 'Network request failed.');
    } on FormatException {
      throw const ParsingException(message: 'Invalid JSON format.');
    } on TypeError {
      throw const ParsingException(message: 'Unexpected data structure.');
    }
  }
}
