import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/notifications_repository.dart';

class DeleteNotificationUseCase {
  final NotificationsRepository _repository;

  const DeleteNotificationUseCase(this._repository);

  Future<Either<Failure, void>> call(int id) async {
    return await _repository.deleteNotification(id);
  }
}
