/// UI'ya ulaşan tek hata tipi. Mesajı kullanıcıya gösterilebilir.
class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Akış (stream) hatalarını kullanıcıya gösterilecek metne çevirir.
/// Repository hataları Failure'a çevirir; başka bir hata gelirse [fallback].
String failureMessage(Object error, String fallback) =>
    error is Failure ? error.message : fallback;
