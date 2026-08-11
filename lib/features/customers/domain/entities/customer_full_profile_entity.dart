import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

class CustomerFullProfileEntity {
  const CustomerFullProfileEntity({
    required this.customer,
    required this.repairs,
    required this.payments,
    required this.totalSpend,
  });

  final CustomerEntity customer;
  final List<RepairEntity> repairs;
  final List<PaymentRecord> payments;
  final double totalSpend;
}
