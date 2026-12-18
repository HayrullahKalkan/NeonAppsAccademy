import 'package:equatable/equatable.dart';

/// Herkese açık profil bilgisi (users/{uid} belgesi).
///
/// AppUser'dan ayrı: AppUser "oturumdaki ben"dir (e-posta, doğrulama durumu);
/// UserProfile ise herhangi bir kullanıcının başkalarına görünen yüzüdür.
class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.username,
    this.displayName,
    this.bio,
    this.photoUrl,
  });

  final String uid;
  final String username;

  /// Eski hesaplarda yok (null): geriye dönük uyumlu.
  final String? displayName;
  final String? bio;
  final String? photoUrl;

  /// Ekranda gösterilecek ad: görünen ad yoksa kullanıcı adı.
  String get nameToShow {
    final name = displayName?.trim();
    return (name == null || name.isEmpty) ? username : name;
  }

  @override
  List<Object?> get props => [uid, username, displayName, bio, photoUrl];
}
