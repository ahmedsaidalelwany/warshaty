import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class UpdateDebtNotificationSetting implements UseCase<void, bool> {
  UpdateDebtNotificationSetting(
    this._storageService,
    this._notificationService,
    this._repairRepository,
  );

  final StorageService _storageService;
  final NotificationService _notificationService;
  final RepairRepository _repairRepository;

  @override
  Future<Either<Failure, void>> call(bool isEnabled) async {
    await _storageService.setDebtDueNotificationsEnabled(isEnabled);

    if (!isEnabled) {
      // Cancel all existing debt reminders by fetching all repairs
      // and checking which ones have outstanding balance and due dates.
      // We can just fetch all repairs for all customers, but since we don't 
      // have a getAllRepairs() we might have to get all customers first, OR
      // we can add getAllRepairs() to the repo if it exists?
      // Let's just fetch all repairs from the stream watchAll() -> first.
      final result = await _repairRepository.watchAll().first;
      await result.fold(
        (failure) async => null,
        (repairs) async {
          for (final repair in repairs) {
            if (repair.remainingAmount > 0 && repair.dueDate != null) {
              try {
                await _notificationService.cancelDebtReminder(repair.id);
              } catch (_) {}
            }
          }
        },
      );
    } else {
      // Re-schedule all existing debt reminders
      final result = await _repairRepository.watchAll().first;
      await result.fold(
        (failure) async => null,
        (repairs) async {
          for (final repair in repairs) {
            if (repair.remainingAmount > 0 && repair.dueDate != null) {
              try {
                await _notificationService.scheduleDebtReminder(
                  repair,
                  'Debt Reminder',
                  'Unpaid balance of ${repair.remainingAmount} for ${repair.customer.name}',
                  repair.dueDate!,
                );
              } catch (_) {}
            }
          }
        },
      );
    }
    return const Right(null);
  }
}
