import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/use_cases/delete_notification_use_case.dart';
import '../../domain/use_cases/get_notifications_use_case.dart';
import '../../domain/use_cases/mark_notification_as_read_use_case.dart';

part 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationAsReadUseCase _markNotificationAsReadUseCase;
  final DeleteNotificationUseCase _deleteNotificationUseCase;

  NotificationsCubit({
    required GetNotificationsUseCase getNotificationsUseCase,
    required MarkNotificationAsReadUseCase markNotificationAsReadUseCase,
    required DeleteNotificationUseCase deleteNotificationUseCase,
  })  : _getNotificationsUseCase = getNotificationsUseCase,
        _markNotificationAsReadUseCase = markNotificationAsReadUseCase,
        _deleteNotificationUseCase = deleteNotificationUseCase,
        super(NotificationsInitial());

  Future<void> loadNotifications({int limit = 20, int offset = 0}) async {
    emit(NotificationsLoading());
    final result = await _getNotificationsUseCase(limit: limit, offset: offset);
    result.fold(
      (failure) => emit(NotificationsError(failure.message)),
      (notifications) => emit(NotificationsLoaded(notifications)),
    );
  }

  Future<void> markAsRead(int id) async {
    final result = await _markNotificationAsReadUseCase(id);
    result.fold(
      (failure) => emit(NotificationsError(failure.message)),
      (_) {
        // Update state locally without re-fetching
        if (state is NotificationsLoaded) {
          final currentNotifications =
              (state as NotificationsLoaded).notifications;
          final updatedNotifications = currentNotifications.map((n) {
            if (n.id == id) {
              return NotificationEntity(
                id: n.id,
                type: n.type,
                title: n.title,
                body: n.body,
                relatedId: n.relatedId,
                relatedType: n.relatedType,
                isRead: true,
                createdAt: n.createdAt,
                updatedAt: n.updatedAt,
                isDeleted: n.isDeleted,
              );
            }
            return n;
          }).toList();
          emit(NotificationsLoaded(updatedNotifications));
        }
      },
    );
  }

  Future<void> deleteNotification(int id) async {
    final result = await _deleteNotificationUseCase(id);
    result.fold(
      (failure) => emit(NotificationsError(failure.message)),
      (_) {
        // Update state locally without re-fetching
        if (state is NotificationsLoaded) {
          final currentNotifications =
              (state as NotificationsLoaded).notifications;
          final updatedNotifications =
              currentNotifications.where((n) => n.id != id).toList();
          emit(NotificationsLoaded(updatedNotifications));
        }
      },
    );
  }
}
