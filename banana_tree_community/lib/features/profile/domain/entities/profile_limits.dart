/// Profil alanlarının sınırları. Firestore Rules'taki sınırlarla aynı olmalı.
abstract final class ProfileLimits {
  static const displayNameMaxLength = 40;
  static const bioMaxLength = 150;
}
