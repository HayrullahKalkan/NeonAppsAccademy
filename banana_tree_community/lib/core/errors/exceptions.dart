/// DataSource'ların fırlattığı teknik hatalar.
/// Kullanıcıya gösterilecek mesaja Repository çevirir.
class UsernameTakenException implements Exception {
  const UsernameTakenException();
}

class GalleryPermissionDeniedException implements Exception {
  const GalleryPermissionDeniedException();
}
