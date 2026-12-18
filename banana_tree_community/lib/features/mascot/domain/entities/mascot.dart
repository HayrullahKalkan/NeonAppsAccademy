import 'package:equatable/equatable.dart';

class Mascot extends Equatable {
  const Mascot({
    required this.id,
    required this.ownerId,
    required this.imageUrl,
    required this.storagePath,
  });

  final String id;
  final String ownerId;

  /// Görevin istediği download URL.
  final String imageUrl;

  /// M8.2'de dosyayı Storage SDK'sıyla indirmek için.
  final String storagePath;

  @override
  List<Object?> get props => [id, ownerId, imageUrl, storagePath];
}
