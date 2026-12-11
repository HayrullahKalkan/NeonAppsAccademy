class Citizen {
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
}
