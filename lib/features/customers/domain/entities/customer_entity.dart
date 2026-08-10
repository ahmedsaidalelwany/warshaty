/// Pure Dart entity representing a customer.
///
/// This is the domain representation — completely independent of Drift,
/// Flutter, or any framework. Used across domain and presentation layers.
class CustomerEntity {
  final int id;
  final String name;
  final String phone;
  final String? address;
  final String? notes;
  final DateTime createdAt;

  const CustomerEntity({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    this.notes,
    required this.createdAt,
  });
}

/// Parameters required to create or update a customer.
///
/// Separates the "input" shape from the "stored" shape ([CustomerEntity]).
class CustomerParams {
  final String name;
  final String phone;
  final String? address;
  final String? notes;

  const CustomerParams({
    required this.name,
    required this.phone,
    this.address,
    this.notes,
  });
}
