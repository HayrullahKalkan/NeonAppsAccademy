import 'package:equatable/equatable.dart';

import '../../../../core/constants/auth_policy.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.email,
    required this.username,
    required this.emailVerified,
    this.profileImageUrl,
  });

  final String uid;
  final String email;
  final String username;
  final bool emailVerified;
  final String? profileImageUrl;

  /// Daring Duck (karar 1A): @neonapps.co adresleri takım üyesidir.
  /// İş kuralı olduğu için widget'ta değil entity'de duruyor.
  bool get isTeamMember =>
      email.toLowerCase().endsWith('@${AuthPolicy.teamEmailDomain}');

  @override
  List<Object?> get props => [
    uid,
    email,
    username,
    emailVerified,
    profileImageUrl,
  ];
}
