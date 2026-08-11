import '../../domain/entities/customer_entity.dart';
import '../../../../core/database/app_database.dart'; // Drift generated class

class CustomerModel extends CustomerEntity {
  const CustomerModel({
    required super.id,
    required super.name,
    required super.phone,
    super.address,
    super.notes,
    required super.createdAt,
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
