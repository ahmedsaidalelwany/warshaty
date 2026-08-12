import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/settings/domain/repositories/settings_repository.dart';

class DeleteAllWorkshopData implements UseCase<void, NoParams> {
  final SettingsRepository repository;
  final NotificationPort notificationPort;

  DeleteAllWorkshopData(this.repository, this.notificationPort);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    final result = await repository.deleteAllWorkshopData();
    return result.map((_) {
      try {
        notificationPort.cancelAllNotifications();
      } catch (e) {}
    });
  }
}
