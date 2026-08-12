/// Localized aggregate for Customer info needed in a Debt context.
class DebtCustomerInfo {
  const DebtCustomerInfo({
    required this.id,
    required this.name,
    required this.phone,
  });
  final int id;
  final String name;
  final String phone;
}

/// Localized aggregate for Repair info needed in a Debt/Payment context.
class DebtRepairInfo {
  const DebtRepairInfo({
    required this.id,
    required this.bikeModel,
    required this.totalCost,
    this.bikePlate,
  });
  final int id;
  final String bikeModel;
  final String? bikePlate;
  final double totalCost;
}

/// Localized aggregate for Payment info needed in a Debt context.
class DebtPaymentInfo {
  const DebtPaymentInfo({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.paymentDate,
    this.repairId,
    this.notes,
  });
  final int id;
  final int customerId;
  final int? repairId;
  final double amount;
  final DateTime paymentDate;
  final String? notes;
}

/// Summarizes a customer's total debt (cost vs paid) across all their repairs.
class CustomerDebtSummary {
  const CustomerDebtSummary({
    required this.customer,
    required this.totalDebt,
    required this.totalPaid,
  });
  final DebtCustomerInfo customer;
  final double totalDebt;
  final double totalPaid;

  double get remainingBalance =>
      (totalDebt - totalPaid).clamp(0.0, double.infinity);
}

/// Represents a combined payment record linked to a customer and its associated repair (if any).
class PaymentRecord {
  const PaymentRecord({
    required this.payment,
    required this.customer,
    this.repair,
  });
  final DebtPaymentInfo payment;
  final DebtCustomerInfo customer;
  final DebtRepairInfo? repair;
}
