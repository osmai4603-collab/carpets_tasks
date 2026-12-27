import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  final int id;
  final String type;
  final String title;
  final String body;
  final int relatedId;
  final String relatedType;
  final bool isRead;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const NotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.relatedId,
    required this.relatedType,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        body,
        relatedId,
        relatedType,
        isRead,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
