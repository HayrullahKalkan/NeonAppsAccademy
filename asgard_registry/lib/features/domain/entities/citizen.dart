import 'package:equatable/equatable.dart';

class Citizen extends Equatable {
  final int? id;
  final String name;
  final String surname;
  final int age;
  final String email;
  final String occupation;
  final String city;

  const Citizen({
    this.id,
    required this.name,
    required this.surname,
    required this.age,
    required this.email,
    required this.occupation,
    required this.city,
  });

  String get fullName => '$name $surname';

  @override
  List<Object?> get props => [id, name, surname, age, email, occupation, city];
}
