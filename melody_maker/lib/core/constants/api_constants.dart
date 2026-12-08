class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.deezer.com';

  static const String search = '/search';
  static const String popularTracks = '/chart/0/tracks';

  static String trackDetail(int id) => '/track/$id';

  static String artistDetail(int id) => '/artist/$id';

  static String albumDetail(int id) => '/album/$id';

  static const Duration connectTimeout = Duration(seconds: 10);

  static const Duration receiveTimeout = Duration(seconds: 15);

  static const Duration sendTimeout = Duration(seconds: 10);
}
