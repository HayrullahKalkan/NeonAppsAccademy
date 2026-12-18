import '../entities/beacon_notification.dart';
import '../repositories/notification_repository.dart';

class WatchNotificationTaps {
  const WatchNotificationTaps(this._repository);
  final NotificationRepository _repository;

  Stream<BeaconNotification> call() => _repository.watchNotificationTaps();
}
