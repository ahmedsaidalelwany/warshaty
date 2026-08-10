
import '../entities/repair_entity.dart';
import '../repositories/repair_repository.dart';

class GetRepairs {
  final RepairRepository _repository;
  GetRepairs(this._repository);
  Stream<List<RepairEntity>> call() => _repository.watchAll();
}

class GetRepairDetails {
  final RepairRepository _repository;
  GetRepairDetails(this._repository);
  Stream<RepairEntity?> call(int id) => _repository.watchById(id);
}

class AddRepair {
  final RepairRepository _repository;
  AddRepair(this._repository);
  Future<int> call(RepairParams params) => _repository.add(params);
}

class UpdateRepair {
  final RepairRepository _repository;
  UpdateRepair(this._repository);
  Future<bool> call(int id, RepairParams params) => _repository.update(id, params);
}

class DeleteRepair {
  final RepairRepository _repository;
  DeleteRepair(this._repository);
  Future<void> call(int id) => _repository.delete(id);
}

class AddRepairPart {
  final RepairRepository _repository;
  AddRepairPart(this._repository);
  Future<void> call(int repairId, int partId, int quantity, double unitPrice) => 
      _repository.addPart(repairId, partId, quantity, unitPrice);
}

class RemoveRepairPart {
  final RepairRepository _repository;
  RemoveRepairPart(this._repository);
  Future<void> call(int repairPartId) => _repository.removePart(repairPartId);
}

class AddRepairPayment {
  final RepairRepository _repository;
  AddRepairPayment(this._repository);
  Future<void> call(int repairId, int customerId, double amount, String? notes) => 
      _repository.addPayment(repairId, customerId, amount, notes);
}
