enum PaymentScheduleStatus {
  scheduled,
  paid,
  overdue,
  cancelled;

  static PaymentScheduleStatus fromString(String value) {
    switch (value) {
      case 'scheduled':
        return PaymentScheduleStatus.scheduled;
      case 'paid':
        return PaymentScheduleStatus.paid;
      case 'overdue':
        return PaymentScheduleStatus.overdue;
      case 'cancelled':
        return PaymentScheduleStatus.cancelled;
      default:
        return PaymentScheduleStatus.scheduled;
    }
  }
}
