import 'package:melody_maker/features/domain/entities/music.dart';

class MusicModel {
  final int id;
  final String title;
  final String artistName;
  final String albumName;
  final String coverUrl;
  final String previewUrl;
  final int duration;

  const MusicModel({
    required this.id,
    required this.title,
    required this.artistName,
    required this.albumName,
    required this.coverUrl,
    required this.previewUrl,
    required this.duration,
  });

  factory MusicModel.fromJson(Map<String, dynamic> json) {
    final artist = json['artist'];
    final album = json['album'];

    final id = json['id'];
    final title = json['title'];

    if (id is! int || title is! String) {
      throw const FormatException('Invalid music data.');
    }

    return MusicModel(
      id: id,
      title: title,
      artistName: artist is Map
          ? artist['name']?.toString() ?? 'Unknown Artist'
          : 'Unknown Artist',
      albumName: album is Map
          ? album['title']?.toString() ?? 'Unknown Album'
          : 'Unknown Album',
      coverUrl: album is Map ? album['cover_medium']?.toString() ?? '' : '',
      previewUrl: json['preview']?.toString() ?? '',
      duration: (json['duration'] as num?)?.toInt() ?? 0,
    );
  }

  Music toEntity() {
    return Music(
      id: id,
      title: title,
      artistName: artistName,
      albumName: albumName,
      coverUrl: coverUrl,
      previewUrl: previewUrl,
      duration: duration,
    );
  }
}
