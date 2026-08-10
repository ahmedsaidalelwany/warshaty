import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/backup_service.dart';
import '../../data/repair_repository_impl.dart';
import '../../domain/entities/repair_entity.dart';
import '../../domain/repositories/repair_repository.dart';
import '../../domain/usecases/repair_usecases.dart';

// ─── Repository ────────────────────────────────────────────────

final repairRepositoryProvider = Provider<RepairRepository>((ref) {
  return RepairRepositoryImpl(ref.watch(databaseProvider));
});

// ─── Use Cases ─────────────────────────────────────────────────

final getRepairsProvider = Provider<GetRepairs>((ref) {
  return GetRepairs(ref.watch(repairRepositoryProvider));
});

final getRepairDetailsProvider = Provider<GetRepairDetails>((ref) {
  return GetRepairDetails(ref.watch(repairRepositoryProvider));
});

final addRepairProvider = Provider<AddRepair>((ref) {
  return AddRepair(ref.watch(repairRepositoryProvider));
});

final updateRepairProvider = Provider<UpdateRepair>((ref) {
  return UpdateRepair(ref.watch(repairRepositoryProvider));
});

final deleteRepairProvider = Provider<DeleteRepair>((ref) {
  return DeleteRepair(ref.watch(repairRepositoryProvider));
});

final addRepairPartProvider = Provider<AddRepairPart>((ref) {
  return AddRepairPart(ref.watch(repairRepositoryProvider));
});

final removeRepairPartProvider = Provider<RemoveRepairPart>((ref) {
  return RemoveRepairPart(ref.watch(repairRepositoryProvider));
});

final addRepairPaymentProvider = Provider<AddRepairPayment>((ref) {
  return AddRepairPayment(ref.watch(repairRepositoryProvider));
});

// ─── Stream Providers (reactive UI) ────────────────────────────

final repairsStreamProvider = StreamProvider<List<RepairEntity>>((ref) {
  return ref.watch(getRepairsProvider).call();
});

final repairDetailsStreamProvider = StreamProvider.family<RepairEntity?, int>((ref, id) {
  return ref.watch(getRepairDetailsProvider).call(id);
});
