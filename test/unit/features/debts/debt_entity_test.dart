import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';

void main() {
  const customer = DebtCustomerInfo(
    id: 1,
    name: 'Ahmed',
    phone: '01000000000',
  );

  group('CustomerDebtSummary', () {
    test('calculates remaining balance', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 1500,
        totalPaid: 400,
      );

      expect(summary.remainingBalance, 1100);
    });

    test('never exposes a negative remaining balance after overpayment', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 1000,
        totalPaid: 1200,
      );

      expect(summary.remainingBalance, 0);
    });

    test('returns zero when debt and payment are equal', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 1000,
        totalPaid: 1000,
      );

      expect(summary.remainingBalance, 0);
    });

    test('returns zero when total paid exceeds total debt', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 0,
        totalPaid: 1,
      );

      expect(summary.remainingBalance, 0);
    });
  });

  group('DebtPaymentInfo', () {
    test('supports both customer-level and repair-level payments', () {
      final date = DateTime(2026, 1, 10);

      const customerPayment = DebtPaymentInfo(
        id: 1,
        customerId: 7,
        amount: 300,
        paymentDate: date,
      );

      const repairPayment = DebtPaymentInfo(
        id: 2,
        customerId: 7,
        repairId: 42,
        amount: 500,
        paymentDate: date,
        notes: 'Partial payment',
      );

      expect(customerPayment.repairId, isNull);
      expect(repairPayment.repairId, 42);
      expect(repairPayment.notes, 'Partial payment');
    });
  });
}
