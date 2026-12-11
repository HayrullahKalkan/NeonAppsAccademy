class CoralFragment {
  final int id;
  final String title;
  final String species;
  final String category;
  final String description;
  final String location;
  final DateTime discoveryDate;

  const CoralFragment({
    this.id = 0,
    required this.title,
    required this.species,
    required this.category,
    required this.description,
    required this.location,
    required this.discoveryDate,
  });

  CoralFragment copyWith({
    int? id,
    String? title,
    String? species,
    String? category,
    String? description,
    String? location,
    DateTime? discoveryDate,
  }) {
    return CoralFragment(
      id: id ?? this.id,
      title: title ?? this.title,
      species: species ?? this.species,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      discoveryDate: discoveryDate ?? this.discoveryDate,
    );
  }
}
