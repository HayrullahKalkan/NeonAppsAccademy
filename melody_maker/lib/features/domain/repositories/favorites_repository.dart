import 'package:melody_maker/features/domain/entities/music.dart';

abstract class FavoritesRepository {
  Future<List<Music>> getFavorites();

  Future<void> saveFavorites(List<Music> favorites);
}
