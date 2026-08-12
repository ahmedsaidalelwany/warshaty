import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class DeleteCustomer implements UseCase<void, int> {
  final CustomerRepository repository;
  final NotificationPort notificationPort;

  DeleteCustomer(this.repository, this.notificationPort);

  @override
  Future<Either<Failure, void>> call(int id) async {
    try {
      await notificationPort.cancelCustomerNotifications(id);
    } catch (_) {}
    return repository.delete(id);
  }
}
