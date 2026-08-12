import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  const NotificationEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.payload,
  });
  final int id;
  final String title;
  final String body;
  final String type;
  final String? payload;
  final bool isRead;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    type,
    payload,
    isRead,
    createdAt,
  ];
}
