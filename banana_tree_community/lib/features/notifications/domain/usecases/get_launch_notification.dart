import '../entities/beacon_notification.dart';
import '../repositories/notification_repository.dart';

class GetLaunchNotification {
  const GetLaunchNotification(this._repository);
  final NotificationRepository _repository;

  Future<BeaconNotification?> call() => _repository.getLaunchNotification();
}
