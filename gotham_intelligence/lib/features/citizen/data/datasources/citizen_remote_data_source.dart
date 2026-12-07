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

/// RESTful API is an architectural approach that allows
/// clients and servers to communicate using resources.
///
/// A RESTful API commonly uses HTTP methods such as:
/// GET, POST, PUT, PATCH and DELETE.
///
/// REST communication is stateless. Each request contains
/// the information required to process that request.
///
/// This project uses an HTTP GET request to retrieve
/// citizen information from the DummyJSON API.
///
/// To communicate with an HTTP API, we need:
/// - A valid endpoint URL.
/// - An HTTP client.
/// - Network connectivity.
/// - The appropriate HTTP method.
/// - Authentication when required by the API.
///
/// The API returns a JSON response, which is converted
/// into a Dart object using CitizenModel.fromJson().
///
/// HTTP status codes are checked to determine whether
/// the request was successful.
///
/// Network errors, timeouts and invalid responses
/// are handled to provide a better user experience.
