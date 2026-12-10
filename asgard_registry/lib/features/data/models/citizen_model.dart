import '../../../../core/constants/database_constants.dart';
import '../../domain/entities/citizen.dart';

class CitizenModel extends Citizen {
  const CitizenModel({
    super.id,
    required super.name,
    required super.surname,
    required super.age,
    required super.email,
    required super.occupation,
    required super.city,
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
