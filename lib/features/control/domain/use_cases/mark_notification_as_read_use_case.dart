import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../repositories/notifications_repository.dart';

class MarkNotificationAsReadUseCase {
  final NotificationsRepository _repository;

  const MarkNotificationAsReadUseCase(this._repository);

  Future<Either<Failure, void>> call(int id) async {
    return await _repository.markNotificationAsRead(id);
  }
}
