import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class GetPaymentsHistory
    implements StreamUseCase<List<PaymentRecord>, NoParams> {
  GetPaymentsHistory(this._repository);
  final DebtRepository _repository;

  @override
  Stream<Either<Failure, List<PaymentRecord>>> call(NoParams params) {
    return _repository.watchPaymentsHistory();
  }
}
