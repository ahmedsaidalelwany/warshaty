import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';

void main() {
  group('CustomerDebtSummary', () {
    const customer = DebtCustomerInfo(id: 1, name: 'Sami', phone: '123');

    test('remainingBalance calculates correctly for partial payment', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 100,
        totalPaid: 50,
      );
      expect(summary.remainingBalance, 50.0);
    });

    test('remainingBalance calculates correctly for exact full payment', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 100,
        totalPaid: 100,
      );
      expect(summary.remainingBalance, 0.0);
    });

    test('remainingBalance clamps to 0.0 if totalPaid exceeds totalDebt', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 100,
        totalPaid: 150,
      );
      expect(summary.remainingBalance, 0.0);
    });

    test('remainingBalance is totalDebt if totalPaid is zero', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 250.75,
        totalPaid: 0,
      );
      expect(summary.remainingBalance, 250.75);
    });

    test('remainingBalance with large floating precision', () {
      const summary = CustomerDebtSummary(
        customer: customer,
        totalDebt: 9999999.99,
        totalPaid: 8888888.88,
      );
      // Floating point math: 1111111.11
      expect(summary.remainingBalance, closeTo(1111111.11, 0.01));
    });
  });
}
