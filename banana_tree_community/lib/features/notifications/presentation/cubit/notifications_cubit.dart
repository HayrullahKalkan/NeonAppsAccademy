import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/inbox_item.dart';
import '../../domain/usecases/mark_inbox_read.dart';
import '../../domain/usecases/watch_inbox.dart';

/// Bildirim kutusu. Alt menüdeki okunmamış rozeti için shell seviyesinde
/// yaşar; bu yüzden sekmeler arasında geçişte sıfırlanmaz.
class NotificationsCubit extends Cubit<List<InboxItem>> {
  NotificationsCubit({required this._watchInbox, required this._markInboxRead})
    : super(const []) {
    _subscription = _watchInbox().listen((items) {
      if (!isClosed) emit(items);
    });
  }

  final WatchInbox _watchInbox;
  final MarkInboxRead _markInboxRead;
  StreamSubscription<List<InboxItem>>? _subscription;

  int get unreadCount => state.where((item) => !item.isRead).length;

  void markAllRead() => _markInboxRead();

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
