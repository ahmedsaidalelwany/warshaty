import 'package:warshaty/core/database/app_database.dart'; // Drift generated class
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

class CustomerModel extends CustomerEntity {
  const CustomerModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.createdAt,
    super.address,
    super.notes,
  });

  factory CustomerModel.fromDb(Customer row) {
    return CustomerModel(
      id: row.id,
      name: row.name,
      phone: row.phone,
      address: row.address,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }
}
