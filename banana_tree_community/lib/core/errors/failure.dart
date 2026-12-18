/// UI'ya ulaşan tek hata tipi. Mesajı kullanıcıya gösterilebilir.
class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}
