import 'package:warshaty/core/services/widget_snapshot_model.dart';

/// Clean Architecture port abstraction for saving and refreshing widget snapshots.
abstract class WidgetSnapshotPort {
  /// Saves the snapshot payload into shared storage.
  Future<void> saveSnapshot(WorkshopWidgetSnapshot snapshot);

  /// Retrieves the current snapshot payload from storage.
  Future<WorkshopWidgetSnapshot?> getSnapshot();

  /// Triggers Android home screen widget UI update.
  Future<void> updateWidget();
}
