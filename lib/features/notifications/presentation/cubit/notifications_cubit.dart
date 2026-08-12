import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/features/notifications/domain/usecases/notification_usecases.dart';
import 'package:warshaty/features/notifications/presentation/cubit/notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required this.getNotificationsUsecase,
    required this.getUnreadCountUsecase,
    required this.markAsReadUsecase,
    required this.clearAllUsecase,
  }) : super(NotificationsInitial());
  final GetNotifications getNotificationsUsecase;
  final GetUnreadCount getUnreadCountUsecase;
  final MarkNotificationAsRead markAsReadUsecase;
  final ClearAllNotifications clearAllUsecase;

  Future<void> loadNotifications() async {
    emit(NotificationsLoading());
    final result = await getNotificationsUsecase();
    result.fold((failure) => emit(NotificationsError(failure.message)), (
      notifications,
    ) async {
      final countResult = await getUnreadCountUsecase();
      final unreadCount = countResult.getOrElse(() => 0);
      emit(NotificationsLoaded(notifications, unreadCount));
    });
  }

  Future<void> markAsRead(int id) async {
    await markAsReadUsecase(id);
    loadNotifications();
  }

  Future<void> clearAll() async {
    await clearAllUsecase();
    loadNotifications();
  }
}
