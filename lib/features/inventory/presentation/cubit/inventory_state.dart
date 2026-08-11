import 'package:equatable/equatable.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class InventoryLoaded extends InventoryState {

  const InventoryLoaded(this.items, {this.isSearchActive = false});
  final List<InventoryItemEntity> items;
  final bool isSearchActive;

  @override
  List<Object?> get props => [items, isSearchActive];
}

class InventoryError extends InventoryState {
  const InventoryError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class InventoryOperationSuccess extends InventoryState {
  const InventoryOperationSuccess(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
