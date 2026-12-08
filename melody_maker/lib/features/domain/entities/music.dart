import 'package:equatable/equatable.dart';

class Music extends Equatable {
  final int id;
  final String title;
  final String artistName;
  final String albumName;
  final String coverUrl;
  final String previewUrl;
  final int duration;

  const Music({
    required this.id,
    required this.title,
    required this.artistName,
    required this.albumName,
    required this.coverUrl,
    required this.previewUrl,
    required this.duration,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    artistName,
    albumName,
    coverUrl,
    previewUrl,
    duration,
  ];
}
