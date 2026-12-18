import '../entities/inbox_item.dart';
import '../repositories/notification_repository.dart';

class WatchInbox {
  const WatchInbox(this._repository);
  final NotificationRepository _repository;

  Stream<List<InboxItem>> call() => _repository.watchInbox();
}
