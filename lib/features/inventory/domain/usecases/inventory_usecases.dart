import '../entities/inventory_item.dart';
import '../repositories/inventory_repository.dart';

class GetInventoryItems {
  final InventoryRepository _repository;
  GetInventoryItems(this._repository);
  Stream<List<InventoryItemEntity>> call() => _repository.watchAll();
}

class SearchInventory {
  final InventoryRepository _repository;
  SearchInventory(this._repository);
  Future<List<InventoryItemEntity>> call(String query) => _repository.search(query);
}

class AddInventoryItem {
  final InventoryRepository _repository;
  AddInventoryItem(this._repository);
  Future<int> call(InventoryItemParams params) => _repository.add(params);
}

class UpdateInventoryItem {
  final InventoryRepository _repository;
  UpdateInventoryItem(this._repository);
  Future<bool> call(int id, InventoryItemParams params) => _repository.update(id, params);
}

class DeleteInventoryItem {
  final InventoryRepository _repository;
  DeleteInventoryItem(this._repository);
  Future<void> call(int id) => _repository.delete(id);
}
