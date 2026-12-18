/// DataSource'ların fırlattığı teknik hatalar.
/// Kullanıcıya gösterilecek mesaja Repository çevirir.
class UsernameTakenException implements Exception {
  const UsernameTakenException();
}

class GalleryPermissionDeniedException implements Exception {
  const GalleryPermissionDeniedException();
}

/// Yapıştırılan metin bir Firebase e-posta giriş linki değil.
class InvalidSignInLinkException implements Exception {
  const InvalidSignInLinkException();
}

/// E-posta linkiyle giriş sadece kayıtlı hesaplar için (profil kayıtta oluşur).
class AccountNotFoundException implements Exception {
  const AccountNotFoundException();
}
