import 'dart:convert';

/// Snapshot model containing workshop metrics for the Android Home Screen Widget.
class WorkshopWidgetSnapshot {
  final double totalDebt;
  final double todayRevenue;
  final int customerCount;
  final int activeOperations;
  final int overduePaymentsCount;
  final int lowStockCount;
  final double nextPaymentAmount;
  final DateTime? nextPaymentDate;
  final DateTime lastUpdated;
  final String locale;

  const WorkshopWidgetSnapshot({
    required this.totalDebt,
    required this.todayRevenue,
    required this.customerCount,
    required this.activeOperations,
    required this.overduePaymentsCount,
    required this.lowStockCount,
    required this.nextPaymentAmount,
    this.nextPaymentDate,
    required this.lastUpdated,
    this.locale = 'ar',
  });

  factory WorkshopWidgetSnapshot.empty({String locale = 'ar'}) {
    return WorkshopWidgetSnapshot(
      totalDebt: 0.0,
      todayRevenue: 0.0,
      customerCount: 0,
      activeOperations: 0,
      overduePaymentsCount: 0,
      lowStockCount: 0,
      nextPaymentAmount: 0.0,
      nextPaymentDate: null,
      lastUpdated: DateTime.now(),
      locale: locale,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalDebt': totalDebt,
      'todayRevenue': todayRevenue,
      'customerCount': customerCount,
      'activeOperations': activeOperations,
      'overduePaymentsCount': overduePaymentsCount,
      'lowStockCount': lowStockCount,
      'nextPaymentAmount': nextPaymentAmount,
      'nextPaymentDate': nextPaymentDate?.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'locale': locale,
    };
  }

  factory WorkshopWidgetSnapshot.fromMap(Map<String, dynamic> map) {
    return WorkshopWidgetSnapshot(
      totalDebt: (map['totalDebt'] as num?)?.toDouble() ?? 0.0,
      todayRevenue: (map['todayRevenue'] as num?)?.toDouble() ?? 0.0,
      customerCount: (map['customerCount'] as num?)?.toInt() ?? 0,
      activeOperations: (map['activeOperations'] as num?)?.toInt() ?? 0,
      overduePaymentsCount: (map['overduePaymentsCount'] as num?)?.toInt() ?? 0,
      lowStockCount: (map['lowStockCount'] as num?)?.toInt() ?? 0,
      nextPaymentAmount: (map['nextPaymentAmount'] as num?)?.toDouble() ?? 0.0,
      nextPaymentDate: map['nextPaymentDate'] != null
          ? DateTime.tryParse(map['nextPaymentDate'].toString())
          : null,
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.tryParse(map['lastUpdated'].toString()) ?? DateTime.now()
          : DateTime.now(),
      locale: map['locale']?.toString() ?? 'ar',
    );
  }

  String toJson() => json.encode(toMap());

  factory WorkshopWidgetSnapshot.fromJson(String source) {
    try {
      final decoded = json.decode(source);
      if (decoded is Map<String, dynamic>) {
        return WorkshopWidgetSnapshot.fromMap(decoded);
      }
    } catch (_) {}
    return WorkshopWidgetSnapshot.empty();
  }
}
