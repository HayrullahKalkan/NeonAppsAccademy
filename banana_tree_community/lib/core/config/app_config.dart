import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  /// debug ve profile derlemelerinde true, release'te false.
  /// Geliştirici araçları (test crash butonu) bu bayrağa bağlı.
  static const showDeveloperTools = !kReleaseMode;
}
