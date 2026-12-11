import '../../../../core/constants/database_constants.dart';
import '../../domain/entities/citizen.dart';

class CitizenModel {
  final int? id;
  final String name;
  final String surname;
  final int age;
  final String email;
  final String occupation;
  final String city;

  const CitizenModel({
    this.id,
    required this.name,
    required this.surname,
    required this.age,
    required this.email,
    required this.occupation,
    required this.city,
  });

  factory CitizenModel.fromMap(Map<String, dynamic> map) {
    return CitizenModel(
      id: map[DatabaseConstants.id] as int,
      name: map[DatabaseConstants.name] as String,
      surname: map[DatabaseConstants.surname] as String,
      age: map[DatabaseConstants.age] as int,
      email: map[DatabaseConstants.email] as String,
      occupation: map[DatabaseConstants.occupation] as String,
      city: map[DatabaseConstants.city] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DatabaseConstants.id: id,
      DatabaseConstants.name: name,
      DatabaseConstants.surname: surname,
      DatabaseConstants.age: age,
      DatabaseConstants.email: email,
      DatabaseConstants.occupation: occupation,
      DatabaseConstants.city: city,
    };
  }

  factory CitizenModel.fromEntity(Citizen citizen) {
    return CitizenModel(
      id: citizen.id,
      name: citizen.name,
      surname: citizen.surname,
      age: citizen.age,
      email: citizen.email,
      occupation: citizen.occupation,
      city: citizen.city,
    );
  }

  Citizen toEntity() {
    return Citizen(
      id: id,
      name: name,
      surname: surname,
      age: age,
      email: email,
      occupation: occupation,
      city: city,
    );
  }
}
