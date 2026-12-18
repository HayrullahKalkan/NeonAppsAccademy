import 'dart:async';

import 'package:banana_tree_community/features/auth/domain/entities/app_user.dart';
import 'package:banana_tree_community/features/comments/domain/entities/comment.dart';
import 'package:banana_tree_community/features/comments/domain/repositories/comment_repository.dart';
import 'package:banana_tree_community/features/home_banner/domain/entities/home_banner.dart';
import 'package:banana_tree_community/features/home_banner/domain/repositories/home_banner_repository.dart';
import 'package:banana_tree_community/features/mascot/domain/entities/mascot.dart';
import 'package:banana_tree_community/features/mascot/domain/repositories/mascot_repository.dart';
import 'package:banana_tree_community/features/notifications/domain/entities/beacon_notification.dart';
import 'package:banana_tree_community/features/notifications/domain/entities/inbox_item.dart';
import 'package:banana_tree_community/features/notifications/domain/repositories/notification_repository.dart';

/// Ekran (yerleşim) testlerinde kullanılan, Firebase'siz sahte depolar.

class FakeCommentRepository implements CommentRepository {
  List<Comment> comments = const [];

  @override
  Stream<List<Comment>> watchComments(String postId) => Stream.value(comments);

  @override
  Future<void> addComment({
    required String postId,
    required AppUser author,
    required String text,
  }) async {}
}

class FakeHomeBannerRepository implements HomeBannerRepository {
  HomeBanner banner = const HomeBanner(
    title: 'Eurovision Song Contest',
    year: 2022,
    imageUrl: '',
    isImageHidden: false,
  );

  @override
  Stream<HomeBanner> watchHomeBanner() => Stream.value(banner);
}

class FakeMascotRepository implements MascotRepository {
  @override
  Future<Mascot> uploadMascot({
    required AppUser owner,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) => Completer<Mascot>().future;

  @override
  Future<void> saveMascotToGallery(Mascot mascot) async {}
}

class FakeNotificationRepository implements NotificationRepository {
  List<InboxItem> inbox = const [];

  @override
  Future<bool> registerDevice(String uid) async => true;

  @override
  Future<void> unregisterDevice() async {}

  @override
  Stream<BeaconNotification> watchNotificationTaps() => const Stream.empty();

  @override
  Future<BeaconNotification?> getLaunchNotification() async => null;

  @override
  Stream<List<InboxItem>> watchInbox() => Stream.value(inbox);

  @override
  void markInboxRead() {}

  @override
  Future<String?> currentToken() async => 'test-fcm-token';
}
