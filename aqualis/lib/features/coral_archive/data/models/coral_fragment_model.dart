import 'package:objectbox/objectbox.dart';

import '../../domain/entities/coral_fragment.dart';

@Entity()
class CoralFragmentModel {
  @Id()
  int id;

  @Index(type: IndexType.value)
  String title;

  String species;

  String category;

  String description;

  String location;

  @Index()
  @Property(type: PropertyType.date)
  DateTime discoveryDate;

  CoralFragmentModel({
    this.id = 0,
    required this.title,
    required this.species,
    required this.category,
    required this.description,
    required this.location,
    required this.discoveryDate,
  });

  factory CoralFragmentModel.fromEntity(CoralFragment entity) {
    return CoralFragmentModel(
      id: entity.id,
      title: entity.title,
      species: entity.species,
      category: entity.category,
      description: entity.description,
      location: entity.location,
      discoveryDate: entity.discoveryDate,
    );
  }

  CoralFragment toEntity() {
    return CoralFragment(
      id: id,
      title: title,
      species: species,
      category: category,
      description: description,
      location: location,
      discoveryDate: discoveryDate,
    );
  }
}
