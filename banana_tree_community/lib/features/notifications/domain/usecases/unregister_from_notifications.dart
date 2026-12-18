import '../repositories/notification_repository.dart';

class UnregisterFromNotifications {
  const UnregisterFromNotifications(this._repository);
  final NotificationRepository _repository;

  Future<void> call() => _repository.unregisterDevice();
}
