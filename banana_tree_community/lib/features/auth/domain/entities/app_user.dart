import 'package:equatable/equatable.dart';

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

  @override
  List<Object?> get props => [
    uid,
    email,
    username,
    emailVerified,
    profileImageUrl,
  ];
}
