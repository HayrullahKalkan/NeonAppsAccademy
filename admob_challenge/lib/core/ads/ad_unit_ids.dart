import 'dart:io';

/// Google'ın TEST kimlikleri. Yayına çıkmadan önce kendi kimliklerini kullan.
abstract final class AdUnitIds {
  static String get banner => _id(
    android: 'ca-app-pub-3940256099942544/6300978111',
    ios: 'ca-app-pub-3940256099942544/2934735716',
  );

  static String get interstitial => _id(
    android: 'ca-app-pub-3940256099942544/1033173712',
    ios: 'ca-app-pub-3940256099942544/4411468910',
  );

  static String get rewarded => _id(
    android: 'ca-app-pub-3940256099942544/5224354917',
    ios: 'ca-app-pub-3940256099942544/1712485313',
  );

  static String _id({required String android, required String ios}) {
    if (Platform.isAndroid) return android;
    if (Platform.isIOS) return ios;
    throw UnsupportedError('AdMob yalnızca Android ve iOS destekler.');
  }
}
