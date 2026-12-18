/// Storage'daki tüm dosya yolları burada üretilir.
/// Yol yapısı Security Rules ile birebir uyumlu olmalı: {folder}/{uid}/{fileId}
abstract final class StoragePaths {
  static String postImage(String uid, String postId) => 'posts/$uid/$postId';

  static String profileImage(String uid, String fileId) =>
      'profile_images/$uid/$fileId';

  static String mascotImage(String uid, String mascotId) =>
      'mascots/$uid/$mascotId';
}
