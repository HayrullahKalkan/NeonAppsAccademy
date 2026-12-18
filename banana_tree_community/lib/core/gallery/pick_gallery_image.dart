import 'package:image_picker/image_picker.dart';

/// Galeriden tek fotoğraf seçtirir; vazgeçilirse null.
///
/// Neden ayrı? Aynı ImagePicker çağrısı üç sayfada (gönderi, maskot, profil)
/// tekrarlanıyordu. Sayfalar artık eklentiyi tanımıyor, sadece "fotoğraf seç"
/// diyor. Boyut küçültme dosyayı yüklemeden önce yapılır (daha az veri).
Future<String?> pickGalleryImage({
  double maxWidth = 1440,
  int imageQuality = 80,
}) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: maxWidth,
    imageQuality: imageQuality,
  );
  return picked?.path;
}
