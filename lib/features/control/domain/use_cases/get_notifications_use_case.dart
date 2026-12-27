import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/notification_entity.dart';
import '../repositories/notifications_repository.dart';

class GetNotificationsUseCase {
  final NotificationsRepository _repository;

  const GetNotificationsUseCase(this._repository);

  Future<Either<Failure, List<NotificationEntity>>> call({int limit = 20, int offset = 0}) async {
    return await _repository.getNotifications(limit: limit, offset: offset);
  }
}
