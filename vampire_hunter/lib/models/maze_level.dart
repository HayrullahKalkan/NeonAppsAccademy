class MazeLevel {
  final int id;
  final String name;
  final String description;
  final int rows;
  final int columns;
  final int trapCount;
  final int hintLimit;
  final bool fogEnabled;
  final bool isTraining;

  const MazeLevel({
    required this.id,
    required this.name,
    required this.description,
    required this.rows,
    required this.columns,
    this.trapCount = 0,
    this.hintLimit = 3,
    this.fogEnabled = false,
    this.isTraining = false,
  });
}
