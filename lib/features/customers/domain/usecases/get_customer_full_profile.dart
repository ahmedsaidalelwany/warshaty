import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_full_profile_entity.dart';
import 'package:warshaty/features/customers/domain/usecases/customer_usecases.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';

class GetCustomerFullProfile
    implements UseCase<CustomerFullProfileEntity, int> {
  GetCustomerFullProfile(
    this._getCustomerById,
    this._getRepairsByCustomer,
    this._getPaymentsByCustomer,
    this._getScheduledPaymentsByCustomer,
  );

  final GetCustomerById _getCustomerById;
  final GetRepairsByCustomer _getRepairsByCustomer;
  final GetPaymentsByCustomer _getPaymentsByCustomer;
  final GetScheduledPaymentsByCustomer _getScheduledPaymentsByCustomer;

  @override
  Future<Either<Failure, CustomerFullProfileEntity>> call(
    int customerId,
  ) async {
    final customerEither = await _getCustomerById(customerId);
    if (customerEither.isLeft())
      return customerEither.fold(Left.new, (_) => throw Exception());

    final customer = customerEither.getOrElse(() => null);
    if (customer == null) {
      return const Left(DatabaseFailure('Customer not found'));
    }

    final repairsEither = await _getRepairsByCustomer(customerId);
    if (repairsEither.isLeft())
      return repairsEither.fold(Left.new, (_) => throw Exception());
    final repairs = repairsEither.getOrElse(() => []);

    final paymentsEither = await _getPaymentsByCustomer(customerId);
    if (paymentsEither.isLeft())
      return paymentsEither.fold(Left.new, (_) => throw Exception());
    final payments = paymentsEither.getOrElse(() => []);

    final scheduledEither = await _getScheduledPaymentsByCustomer(customerId);
    if (scheduledEither.isLeft())
      return scheduledEither.fold(Left.new, (_) => throw Exception());
    final scheduledPayments = scheduledEither.getOrElse(() => []);

    return Right(
      CustomerFullProfileEntity(
        customer: customer,
        repairs: repairs,
        payments: payments,
        scheduledPayments: scheduledPayments,
      ),
    );
  }
}
