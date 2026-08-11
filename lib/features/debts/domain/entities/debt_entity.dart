/// Localized aggregate for Customer info needed in a Debt context.
class DebtCustomerInfo {
  final int id;
  final String name;
  final String phone;

  const DebtCustomerInfo({
    required this.id,
    required this.name,
    required this.phone,
  });
}

/// Localized aggregate for Repair info needed in a Debt/Payment context.
class DebtRepairInfo {
  final int id;
  final String bikeModel;
  final String? bikePlate;
  final double totalCost;

  const DebtRepairInfo({
    required this.id,
    required this.bikeModel,
    this.bikePlate,
    required this.totalCost,
  });
}

/// Localized aggregate for Payment info needed in a Debt context.
class DebtPaymentInfo {
  final int id;
  final int customerId;
  final int? repairId;
  final double amount;
  final DateTime paymentDate;
  final String? notes;

  const DebtPaymentInfo({
    required this.id,
    required this.customerId,
    this.repairId,
    required this.amount,
    required this.paymentDate,
    this.notes,
  });
}

/// Summarizes a customer's total debt (cost vs paid) across all their repairs.
class CustomerDebtSummary {
  final DebtCustomerInfo customer;
  final double totalDebt;
  final double totalPaid;

  const CustomerDebtSummary({
    required this.customer,
    required this.totalDebt,
    required this.totalPaid,
  });

  double get remainingBalance => (totalDebt - totalPaid).clamp(0.0, double.infinity);
}

/// Represents a combined payment record linked to a customer and its associated repair (if any).
class PaymentRecord {
  final DebtPaymentInfo payment;
  final DebtCustomerInfo customer;
  final DebtRepairInfo? repair;

  const PaymentRecord({
    required this.payment,
    required this.customer,
    this.repair,
  });
}
