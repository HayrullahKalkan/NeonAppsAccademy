import '../../domain/entities/citizen.dart';

class CitizenModel extends Citizen {
  const CitizenModel({
    required super.firstName,
    required super.lastName,
    required super.age,
    required super.gender,
    required super.email,
    required super.phone,
    required super.username,
    required super.birthDate,
    required super.bloodGroup,
    required super.height,
    required super.weight,
    required super.eyeColor,
  });

  factory CitizenModel.fromJson(Map<String, dynamic> json) {
    return CitizenModel(
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      age: json['age'] as int,
      gender: json['gender'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      username: json['username'] as String,
      birthDate: json['birthDate'] as String,
      bloodGroup: json['bloodGroup'] as String,
      height: (json['height'] as num).toDouble(),
      weight: (json['weight'] as num).toDouble(),
      eyeColor: json['eyeColor'] as String,
    );
  }
}
