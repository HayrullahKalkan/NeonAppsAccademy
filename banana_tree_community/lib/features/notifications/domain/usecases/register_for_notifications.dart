import '../repositories/notification_repository.dart';

class RegisterForNotifications {
  const RegisterForNotifications(this._repository);
  final NotificationRepository _repository;

  Future<bool> call(String uid) => _repository.registerDevice(uid);
}
