import '../models/notification_model.dart';

abstract class NotificationsLocalDataSource {
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0});
  Future<void> markNotificationAsRead(int id);
  Future<void> deleteNotification(int id);
}
