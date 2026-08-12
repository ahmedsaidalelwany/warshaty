import 'package:dartz/dartz.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._database);
  final AppDatabase _database;

  @override
  Future<Either<Failure, void>> deleteAllWorkshopData() async {
    try {
      await _database.deleteAllWorkshopData();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
