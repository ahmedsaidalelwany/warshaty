import '../../domain/entities/debt_entity.dart';

class DebtCustomerInfoModel extends DebtCustomerInfo {
  const DebtCustomerInfoModel({
    required super.id,
    required super.name,
    required super.phone,
  });
}

class DebtRepairInfoModel extends DebtRepairInfo {
  const DebtRepairInfoModel({
    required super.id,
    required super.bikeModel,
    super.bikePlate,
    required super.totalCost,
  });
}

class DebtPaymentInfoModel extends DebtPaymentInfo {
  const DebtPaymentInfoModel({
    required super.id,
    required super.customerId,
    super.repairId,
    required super.amount,
    required super.paymentDate,
    super.notes,
  });
}

class CustomerDebtSummaryModel extends CustomerDebtSummary {
  const CustomerDebtSummaryModel({
    required super.customer,
    required super.totalDebt,
    required super.totalPaid,
  });
}

class PaymentRecordModel extends PaymentRecord {
  const PaymentRecordModel({
    required super.payment,
    required super.customer,
    super.repair,
  });
}
