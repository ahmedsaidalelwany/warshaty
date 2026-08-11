import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import '../entities/repair_entity.dart';
import '../repositories/repair_repository.dart';

class GetRepairs implements StreamUseCase<List<RepairEntity>, NoParams> {
  final RepairRepository _repository;
  GetRepairs(this._repository);
  
  @override
  Stream<Either<Failure, List<RepairEntity>>> call(NoParams params) => _repository.watchAll();
}

class GetRepairDetails implements StreamUseCase<RepairEntity?, int> {
  final RepairRepository _repository;
  GetRepairDetails(this._repository);
  
  @override
  Stream<Either<Failure, RepairEntity?>> call(int id) => _repository.watchById(id);
}

class AddRepair implements UseCase<int, RepairParams> {
  final RepairRepository _repository;
  AddRepair(this._repository);
  
  @override
  Future<Either<Failure, int>> call(RepairParams params) => _repository.add(params);
}

class UpdateRepairParams {
  final int id;
  final RepairParams params;
  const UpdateRepairParams(this.id, this.params);
}

class UpdateRepair implements UseCase<bool, UpdateRepairParams> {
  final RepairRepository _repository;
  UpdateRepair(this._repository);
  
  @override
  Future<Either<Failure, bool>> call(UpdateRepairParams params) => _repository.update(params.id, params.params);
}

class DeleteRepair implements UseCase<void, int> {
  final RepairRepository _repository;
  DeleteRepair(this._repository);
  
  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}

class AddRepairPart implements UseCase<void, AddRepairPartParams> {
  final RepairRepository _repository;
  AddRepairPart(this._repository);
  
  @override
  Future<Either<Failure, void>> call(AddRepairPartParams params) => 
      _repository.addPart(params.repairId, params.partId, params.quantity, params.unitPrice);
}

class RemoveRepairPart implements UseCase<void, int> {
  final RepairRepository _repository;
  RemoveRepairPart(this._repository);
  
  @override
  Future<Either<Failure, void>> call(int repairPartId) => _repository.removePart(repairPartId);
}

class AddRepairPaymentParams {
  final int repairId;
  final int customerId;
  final double amount;
  final String? notes;
  const AddRepairPaymentParams(this.repairId, this.customerId, this.amount, this.notes);
}

class AddRepairPayment implements UseCase<void, AddRepairPaymentParams> {
  final RepairRepository _repository;
  AddRepairPayment(this._repository);
  
  @override
  Future<Either<Failure, void>> call(AddRepairPaymentParams params) => 
      _repository.addPayment(params.repairId, params.customerId, params.amount, params.notes);
}

class CreateRepairWithDetailsParams {
  final RepairParams repair;
  final List<AddRepairPartParams> parts;
  final double initialPayment;

  const CreateRepairWithDetailsParams({
    required this.repair,
    required this.parts,
    required this.initialPayment,
  });
}

class CreateRepairWithDetails implements UseCase<int, CreateRepairWithDetailsParams> {
  final RepairRepository _repository;
  CreateRepairWithDetails(this._repository);
  
  @override
  Future<Either<Failure, int>> call(CreateRepairWithDetailsParams params) => 
      _repository.createRepairWithDetails(params.repair, params.parts, params.initialPayment);
}
