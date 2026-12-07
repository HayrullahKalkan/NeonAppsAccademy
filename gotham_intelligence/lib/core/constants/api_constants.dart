class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static const String usersEndpoint = '/users';
  static String citizenUrl(int id) {
    return '$baseUrl$usersEndpoint/$id';
  }
}
