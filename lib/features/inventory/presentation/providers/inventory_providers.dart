import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/backup_service.dart';
import '../../data/inventory_repository_impl.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/inventory_usecases.dart';

// ─── Repository ────────────────────────────────────────────────

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepositoryImpl(ref.watch(databaseProvider));
});

// ─── Use Cases ─────────────────────────────────────────────────

final getInventoryItemsProvider = Provider<GetInventoryItems>((ref) {
  return GetInventoryItems(ref.watch(inventoryRepositoryProvider));
});

final searchInventoryProvider = Provider<SearchInventory>((ref) {
  return SearchInventory(ref.watch(inventoryRepositoryProvider));
});

final addInventoryItemProvider = Provider<AddInventoryItem>((ref) {
  return AddInventoryItem(ref.watch(inventoryRepositoryProvider));
});

final updateInventoryItemProvider = Provider<UpdateInventoryItem>((ref) {
  return UpdateInventoryItem(ref.watch(inventoryRepositoryProvider));
});

final deleteInventoryItemProvider = Provider<DeleteInventoryItem>((ref) {
  return DeleteInventoryItem(ref.watch(inventoryRepositoryProvider));
});

// ─── Stream Providers (reactive UI) ────────────────────────────

final inventoryStreamProvider = StreamProvider<List<InventoryItemEntity>>((ref) {
  return ref.watch(getInventoryItemsProvider).call();
});
