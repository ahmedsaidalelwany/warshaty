import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';

abstract class SettingsRepository {
  Future<Either<Failure, void>> deleteAllWorkshopData();
}
