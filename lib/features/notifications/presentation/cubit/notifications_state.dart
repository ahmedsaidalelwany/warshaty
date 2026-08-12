import 'package:equatable/equatable.dart';
import 'package:warshaty/features/notifications/domain/entities/notification_entity.dart';

abstract class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  const NotificationsLoaded(this.notifications, this.unreadCount);
  final List<NotificationEntity> notifications;
  final int unreadCount;
  @override
  List<Object?> get props => [notifications, unreadCount];
}

class NotificationsError extends NotificationsState {
  const NotificationsError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
