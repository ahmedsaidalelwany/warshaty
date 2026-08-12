import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/settings/domain/repositories/settings_repository.dart';

class DeleteAllWorkshopData implements UseCase<void, NoParams> {
  final SettingsRepository repository;
  final NotificationPort notificationPort;
  final WidgetSyncService? widgetSyncService;

  DeleteAllWorkshopData(
    this.repository,
    this.notificationPort, [
    this.widgetSyncService,
  ]);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    final result = await repository.deleteAllWorkshopData();
    return result.map((_) {
      try {
        notificationPort.cancelAllNotifications();
      } catch (e) {}
      try {
        widgetSyncService?.resetWidget();
      } catch (e) {}
    });
  }
}
