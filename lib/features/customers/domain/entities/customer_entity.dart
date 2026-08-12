/// Pure Dart entity representing a customer.
///
/// This is the domain representation — completely independent of Drift,
/// Flutter, or any framework. Used across domain and presentation layers.
class CustomerEntity {
  const CustomerEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.createdAt,
    this.address,
    this.notes,
  });
  final int id;
  final String name;
  final String phone;
  final String? address;
  final String? notes;
  final DateTime createdAt;
}

/// Parameters required to create or update a customer.
///
/// Separates the "input" shape from the "stored" shape ([CustomerEntity]).
class CustomerParams {
  const CustomerParams({
    required this.name,
    required this.phone,
    this.address,
    this.notes,
  });
  final String name;
  final String phone;
  final String? address;
  final String? notes;
}

/// Localized aggregate for a repair belonging to a customer.
class CustomerRepairInfo {
  const CustomerRepairInfo({
    required this.id,
    required this.bikeModel,
    required this.problemDescription,
    required this.totalCost,
    required this.remainingAmount,
    required this.status,
  });
  final int id;
  final String bikeModel;
  final String problemDescription;
  final double totalCost;
  final double remainingAmount;
  final String status;
}

/// Localized aggregate for a payment belonging to a customer.
class CustomerPaymentInfo {
  const CustomerPaymentInfo({
    required this.id,
    required this.amount,
    required this.paymentDate,
    this.notes,
  });
  final int id;
  final double amount;
  final String? notes;
  final DateTime paymentDate;
}
