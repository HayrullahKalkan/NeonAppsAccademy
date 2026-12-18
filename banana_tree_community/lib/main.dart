import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/crash/firebase_crash_reporter.dart';
import 'core/gallery/gallery_local_data_source.dart';
import 'core/storage/storage_remote_data_source.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/comments/data/datasources/comment_remote_data_source.dart';
import 'features/comments/data/repositories/comment_repository_impl.dart';
import 'features/home_banner/data/datasources/remote_config_data_source.dart';
import 'features/home_banner/data/repositories/home_banner_repository_impl.dart';
import 'features/mascot/data/datasources/mascot_remote_data_source.dart';
import 'features/mascot/data/repositories/mascot_repository_impl.dart';
import 'features/notifications/data/datasources/background_message_handler.dart';
import 'features/notifications/data/datasources/notification_inbox_local_data_source.dart';
import 'features/notifications/data/datasources/push_notification_data_source.dart';
import 'features/notifications/data/datasources/token_remote_data_source.dart';
import 'features/notifications/data/repositories/notification_repository_impl.dart';
import 'features/posts/data/datasources/post_remote_data_source.dart';
import 'features/posts/data/repositories/post_repository_impl.dart';
import 'features/profile/data/datasources/profile_remote_data_source.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Hata yakalayıcılar mümkün olduğunca ERKEN kurulmalı:
  // bundan sonraki her satırda oluşan çökme de raporlanır.
  final crashReporter = FirebaseCrashReporter()..installErrorHandlers();

  // Etheria: arka planda / uygulama kapalıyken gelen mesajlar için.
  // runApp'ten önce, uygulama başlarken kaydedilmeli.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Bildirim kanalları ve FCM dinleyicileri: ilk karede hazır olmalı.
  final pushNotifications = PushNotificationDataSourceImpl();
  await pushNotifications.initialize();

  // Composition root: somut sınıflar sadece burada birbirine bağlanır.
  final storage = StorageRemoteDataSourceImpl();

  final authRepository = AuthRepositoryImpl(AuthRemoteDataSourceImpl());
  final postRepository = PostRepositoryImpl(
    remote: PostRemoteDataSourceImpl(),
    storage: storage,
  );
  final commentRepository = CommentRepositoryImpl(
    CommentRemoteDataSourceImpl(),
  );
  final mascotRepository = MascotRepositoryImpl(
    remote: MascotRemoteDataSourceImpl(),
    storage: storage,
    gallery: GalleryLocalDataSourceImpl(),
  );
  final homeBannerRepository = HomeBannerRepositoryImpl(
    RemoteConfigDataSourceImpl(),
  );
  final notificationRepository = NotificationRepositoryImpl(
    push: pushNotifications,
    tokens: TokenRemoteDataSourceImpl(),
    inbox: NotificationInboxLocalDataSource(),
  );
  final profileRepository = ProfileRepositoryImpl(
    remote: ProfileRemoteDataSourceImpl(),
    storage: storage,
  );

  runApp(
    BananaTreeApp(
      crashReporter: crashReporter,
      authRepository: authRepository,
      postRepository: postRepository,
      commentRepository: commentRepository,
      mascotRepository: mascotRepository,
      homeBannerRepository: homeBannerRepository,
      notificationRepository: notificationRepository,
      profileRepository: profileRepository,
    ),
  );
}
