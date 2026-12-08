import 'package:melody_maker/features/domain/entities/music.dart';

abstract class MusicRepository {
  Future<List<Music>> getPopularTracks();

  Future<List<Music>> searchTracks(String query);

  Future<Music> getTrackDetail(int id);

  void cancelSearch();
}
