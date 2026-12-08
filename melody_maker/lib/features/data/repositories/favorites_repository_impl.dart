import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:melody_maker/features/domain/entities/music.dart';
import 'package:melody_maker/features/domain/repositories/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  static const String _favoritesKey = 'favorites_v1';

  final SharedPreferencesAsync _preferences;

  FavoritesRepositoryImpl({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  @override
  Future<List<Music>> getFavorites() async {
    final jsonString = await _preferences.getString(_favoritesKey);

    if (jsonString == null) {
      return [];
    }

    final decoded = jsonDecode(jsonString) as List<dynamic>;

    return decoded.map((item) {
      final json = item as Map<String, dynamic>;

      return Music(
        id: json['id'] as int,
        title: json['title'] as String,
        artistName: json['artistName'] as String,
        albumName: json['albumName'] as String,
        coverUrl: json['coverUrl'] as String,
        previewUrl: json['previewUrl'] as String,
        duration: json['duration'] as int,
      );
    }).toList();
  }

  @override
  Future<void> saveFavorites(List<Music> favorites) async {
    final jsonList = favorites.map((music) {
      return {
        'id': music.id,
        'title': music.title,
        'artistName': music.artistName,
        'albumName': music.albumName,
        'coverUrl': music.coverUrl,
        'previewUrl': music.previewUrl,
        'duration': music.duration,
      };
    }).toList();

    await _preferences.setString(_favoritesKey, jsonEncode(jsonList));
  }
}
