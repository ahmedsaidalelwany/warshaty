import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_state.dart';

class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit({
    required this.getInventoryItems,
    required this.searchInventory,
    required this.addInventoryItem,
    required this.updateInventoryItem,
    required this.deleteInventoryItem,
  }) : super(InventoryInitial()) {
    loadInventory();
  }

  final GetInventoryItems getInventoryItems;
  final SearchInventory searchInventory;
  final AddInventoryItem addInventoryItem;
  final UpdateInventoryItem updateInventoryItem;
  final DeleteInventoryItem deleteInventoryItem;

  StreamSubscription<Either<Failure, List<InventoryItemEntity>>>? _subscription;

  void loadInventory() {
    emit(InventoryLoading());
    unawaited(_subscription?.cancel());
    _subscription = getInventoryItems(NoParams()).listen(
      (failureOrItems) {
        failureOrItems.fold(
          (failure) => emit(InventoryError(failure.message)),
          (items) => emit(InventoryLoaded(items)),
        );
      },
    );
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      loadInventory();
      return;
    }
    
    emit(InventoryLoading());
    unawaited(_subscription?.cancel());
    
    final result = await searchInventory(query);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (items) => emit(InventoryLoaded(items, isSearchActive: true)),
    );
  }

  Future<void> add(InventoryItemParams params) async {
    final result = await addInventoryItem(params);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) {
        emit(const InventoryOperationSuccess('Item added successfully'));
        loadInventory();
      },
    );
  }

  Future<void> updateItem(int id, InventoryItemParams params) async {
    final result = await updateInventoryItem(UpdateInventoryItemParams(id: id, params: params));
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) {
        emit(const InventoryOperationSuccess('Item updated successfully'));
        loadInventory();
      },
    );
  }

  Future<void> delete(int id) async {
    final result = await deleteInventoryItem(id);
    result.fold(
      (failure) => emit(InventoryError(failure.message)),
      (_) {
        emit(const InventoryOperationSuccess('Item deleted successfully'));
        loadInventory();
      },
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
