import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class GetRepairs implements StreamUseCase<List<RepairEntity>, NoParams> {
  GetRepairs(this._repository);
  final RepairRepository _repository;
  
  @override
  Stream<Either<Failure, List<RepairEntity>>> call(NoParams params) => _repository.watchAll();
}

class GetRepairDetails implements StreamUseCase<RepairEntity?, int> {
  GetRepairDetails(this._repository);
  final RepairRepository _repository;
  
  @override
  Stream<Either<Failure, RepairEntity?>> call(int id) => _repository.watchById(id);
}

class AddRepair implements UseCase<int, RepairParams> {
  AddRepair(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, int>> call(RepairParams params) => _repository.add(params);
}

class UpdateRepairParams {
  const UpdateRepairParams(this.id, this.params);
  final int id;
  final RepairParams params;
}

class UpdateRepair implements UseCase<bool, UpdateRepairParams> {
  UpdateRepair(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, bool>> call(UpdateRepairParams params) => _repository.update(params.id, params.params);
}

class DeleteRepair implements UseCase<void, int> {
  DeleteRepair(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}

class AddRepairPart implements UseCase<void, AddRepairPartParams> {
  AddRepairPart(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(AddRepairPartParams params) => 
      _repository.addPart(params.repairId, params.partId, params.quantity, params.unitPrice);
}

class RemoveRepairPart implements UseCase<void, int> {
  RemoveRepairPart(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(int repairPartId) => _repository.removePart(repairPartId);
}

class AddRepairPaymentParams {
  const AddRepairPaymentParams(this.repairId, this.customerId, this.amount, this.notes);
  final int repairId;
  final int customerId;
  final double amount;
  final String? notes;
}

class AddRepairPayment implements UseCase<void, AddRepairPaymentParams> {
  AddRepairPayment(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(AddRepairPaymentParams params) => 
      _repository.addPayment(params.repairId, params.customerId, params.amount, params.notes);
}

class CreateRepairWithDetailsParams {

  const CreateRepairWithDetailsParams({
    required this.repair,
    required this.parts,
    required this.initialPayment,
  });
  final RepairParams repair;
  final List<AddRepairPartParams> parts;
  final double initialPayment;
}

class CreateRepairWithDetails implements UseCase<int, CreateRepairWithDetailsParams> {
  CreateRepairWithDetails(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, int>> call(CreateRepairWithDetailsParams params) => 
      _repository.createRepairWithDetails(params.repair, params.parts, params.initialPayment);
}

class GetRepairsByCustomer implements UseCase<List<RepairEntity>, int> {
  GetRepairsByCustomer(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, List<RepairEntity>>> call(int customerId) => _repository.getRepairsByCustomer(customerId);
}
