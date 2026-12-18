import 'package:equatable/equatable.dart';

class HomeBanner extends Equatable {
  const HomeBanner({
    required this.title,
    required this.year,
    required this.imageUrl,
    required this.isImageHidden,
  });

  final String title; // görevdeki "string"
  final int year; // görevdeki "number"
  final String imageUrl; // görevdeki "image"
  final bool isImageHidden; // görevdeki "isHidden"

  /// Görsel gizli değilse ve geçerli bir adres varsa gösterilir.
  bool get showImage => !isImageHidden && imageUrl.isNotEmpty;

  @override
  List<Object?> get props => [title, year, imageUrl, isImageHidden];
}
