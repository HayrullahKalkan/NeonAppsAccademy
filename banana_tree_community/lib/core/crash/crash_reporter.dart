/// Uygulamanın hata raporlama sözleşmesi.
/// Presentation ve diğer katmanlar Crashlytics'i değil, bunu tanır.
abstract interface class CrashReporter {
  /// Raporları bir kullanıcıyla ilişkilendirir. Sadece uid; kişisel veri değil.
  Future<void> setUserId(String? uid);

  /// Yakalanmış bir hatayı raporlar (varsayılan: non-fatal).
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  });

  /// Uygulamayı bilerek çökertir. SADECE geliştirici araçlarında kullanılır.
  void testCrash();
}
