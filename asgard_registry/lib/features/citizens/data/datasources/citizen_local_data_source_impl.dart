import '../../../../core/constants/database_constants.dart';
import '../../../../core/database/database_helper.dart';

import '../models/citizen_model.dart';
import 'citizen_local_data_source.dart';

class CitizenLocalDataSourceImpl implements CitizenLocalDataSource {
  final DatabaseHelper _databaseHelper;

  CitizenLocalDataSourceImpl(this._databaseHelper);

  @override
  Future<List<CitizenModel>> getCitizens() async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      DatabaseConstants.citizenTable,
      orderBy: '${DatabaseConstants.id} DESC',
    );

    return result.map((map) => CitizenModel.fromMap(map)).toList();
  }

  @override
  Future<int> addCitizen(CitizenModel citizen) async {
    final db = await _databaseHelper.database;

    final values = citizen.toMap()..remove(DatabaseConstants.id);

    return db.insert(DatabaseConstants.citizenTable, values);
  }

  @override
  Future<void> updateCitizen(CitizenModel citizen) async {
    if (citizen.id == null) {
      throw ArgumentError('Citizen ID cannot be null');
    }

    final db = await _databaseHelper.database;

    final values = citizen.toMap()..remove(DatabaseConstants.id);

    final affectedRows = await db.update(
      DatabaseConstants.citizenTable,
      values,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [citizen.id],
    );

    if (affectedRows == 0) {
      throw StateError('Citizen not found');
    }
  }

  @override
  Future<void> deleteCitizen(int id) async {
    final db = await _databaseHelper.database;

    final affectedRows = await db.delete(
      DatabaseConstants.citizenTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );

    if (affectedRows == 0) {
      throw StateError('Citizen not found');
    }
  }
}
