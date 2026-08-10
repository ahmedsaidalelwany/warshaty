/// Represents the lifecycle status of a repair work order.
///
/// Replaces hardcoded status strings ('pending', 'in_progress', etc.)
/// scattered throughout the codebase with a type-safe enum.
enum RepairStatus {
  pending,
  inProgress,
  completed,
  delivered;

  /// Converts a database string value to [RepairStatus].
  ///
  /// Falls back to [RepairStatus.pending] for unrecognized values.
  static RepairStatus fromString(String value) {
    return switch (value) {
      'pending' => RepairStatus.pending,
      'in_progress' => RepairStatus.inProgress,
      'completed' => RepairStatus.completed,
      'delivered' => RepairStatus.delivered,
      _ => RepairStatus.pending,
    };
  }

  /// Converts this enum to the database string representation.
  String toDbString() {
    return switch (this) {
      RepairStatus.pending => 'pending',
      RepairStatus.inProgress => 'in_progress',
      RepairStatus.completed => 'completed',
      RepairStatus.delivered => 'delivered',
    };
  }

  /// Whether this status represents a terminal state (completed or delivered).
  bool get isTerminal => this == completed || this == delivered;
}
