enum OperationType { maintenance, sparePartSale, oilChange }

extension OperationTypeX on OperationType {
  String get name {
    switch (this) {
      case OperationType.maintenance:
        return 'maintenance';
      case OperationType.sparePartSale:
        return 'sparePartSale';
      case OperationType.oilChange:
        return 'oilChange';
    }
  }

  static OperationType fromString(String? value) {
    switch (value) {
      case 'sparePartSale':
        return OperationType.sparePartSale;
      case 'oilChange':
        return OperationType.oilChange;
      case 'maintenance':
      default:
        return OperationType.maintenance;
    }
  }
}
