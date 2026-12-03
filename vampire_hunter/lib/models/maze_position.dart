import 'direction.dart';

class MazePosition {
  final int row;
  final int column;

  const MazePosition({required this.row, required this.column});

  MazePosition copyWith({int? row, int? column}) {
    return MazePosition(row: row ?? this.row, column: column ?? this.column);
  }

  MazePosition move(Direction direction) {
    return MazePosition(
      row: row + direction.rowOffset,
      column: column + direction.columnOffset,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MazePosition && other.row == row && other.column == column;
  }

  @override
  int get hashCode => Object.hash(row, column);

  @override
  String toString() => '($row, $column)';
}
