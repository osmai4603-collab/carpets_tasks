import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/notification_entity.dart';

abstract class NotificationsRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications({int limit = 20, int offset = 0});
  Future<Either<Failure, void>> markNotificationAsRead(int id);
  Future<Either<Failure, void>> deleteNotification(int id);
}
