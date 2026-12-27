import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_local_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsLocalDataSource _localDataSource;

  NotificationsRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final notifications = await _localDataSource.getNotifications(
        limit: limit,
        offset: offset,
      );
      return Right(notifications);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء جلب الإشعارات: \$e'));
    }
  }

  @override
  Future<Either<Failure, void>> markNotificationAsRead(int id) async {
    try {
      await _localDataSource.markNotificationAsRead(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء تحديث حالة الإشعار: \$e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(int id) async {
    try {
      await _localDataSource.deleteNotification(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء حذف الإشعار: \$e'));
    }
  }
}
