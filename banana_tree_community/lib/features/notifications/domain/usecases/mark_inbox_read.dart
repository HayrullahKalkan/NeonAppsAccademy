import '../repositories/notification_repository.dart';

class MarkInboxRead {
  const MarkInboxRead(this._repository);
  final NotificationRepository _repository;

  void call() => _repository.markInboxRead();
}
