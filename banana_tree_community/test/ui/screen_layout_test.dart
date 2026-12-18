import 'package:banana_tree_community/app/shell/app_bottom_navigation_bar.dart';
import 'package:banana_tree_community/features/auth/presentation/pages/email_link_page.dart';
import 'package:banana_tree_community/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:banana_tree_community/features/auth/presentation/pages/login_page.dart';
import 'package:banana_tree_community/features/auth/presentation/pages/register_page.dart';
import 'package:banana_tree_community/features/auth/presentation/pages/splash_page.dart';
import 'package:banana_tree_community/features/auth/presentation/pages/verify_email_page.dart';
import 'package:banana_tree_community/features/comments/domain/entities/comment.dart';
import 'package:banana_tree_community/features/developer/presentation/pages/developer_page.dart';
import 'package:banana_tree_community/features/explore/presentation/pages/explore_page.dart';
import 'package:banana_tree_community/features/home_banner/domain/entities/home_banner.dart';
import 'package:banana_tree_community/features/mascot/domain/entities/mascot.dart';
import 'package:banana_tree_community/features/mascot/presentation/pages/mascot_detail_page.dart';
import 'package:banana_tree_community/features/mascot/presentation/pages/mascot_page.dart';
import 'package:banana_tree_community/features/notifications/domain/entities/beacon_notification.dart';
import 'package:banana_tree_community/features/notifications/domain/entities/inbox_item.dart';
import 'package:banana_tree_community/features/notifications/presentation/pages/notifications_page.dart';
import 'package:banana_tree_community/features/posts/domain/entities/post.dart';
import 'package:banana_tree_community/features/posts/presentation/pages/create_post_page.dart';
import 'package:banana_tree_community/features/posts/presentation/pages/feed_page.dart';
import 'package:banana_tree_community/features/posts/presentation/pages/post_detail_page.dart';
import 'package:banana_tree_community/features/profile/domain/entities/user_profile.dart';
import 'package:banana_tree_community/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:banana_tree_community/features/profile/presentation/pages/profile_page.dart';
import 'package:banana_tree_community/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screen_harness.dart';

// Uzun metinler bilerek seçildi: taşma sorunları kısa metinle görünmez.
const _longText =
    'Muz fidanım bu hafta iki yeni yaprak çıkardı, toprağı biraz daha '
    'nemli tutmaya başladım ve güneş alan pencerenin önüne taşıdım. '
    'Sizce gübre zamanı geldi mi?';

final _posts = [
  Post(
    id: 'p1',
    authorId: 'uid-1',
    authorUsername: 'filiz_cok_uzun_kullanici',
    imageUrl: '',
    description: _longText,
    likeCount: 12,
    createdAt: DateTime(2026, 12, 1),
  ),
  const Post(
    id: 'p2',
    authorId: 'uid-2',
    authorUsername: 'muz',
    imageUrl: '',
    description: '',
  ),
];

const _profile = UserProfile(
  uid: 'uid-1',
  username: 'filiz',
  displayName: 'Filiz Yeşilyaprak Bahçıvanoğlu',
  bio: 'Balkonda üç muz ağacı ve bir avokado yetiştiriyorum. '
      'Neon Apps Academy öğrencisi.',
);

FakeRepositories _withData() {
  final repos = FakeRepositories()
    ..posts.posts = _posts
    ..profiles.profile = _profile
    ..comments.comments = [
      Comment(
        id: 'c1',
        authorId: 'uid-2',
        authorUsername: 'muz',
        text: _longText,
        createdAt: DateTime(2026, 12, 2),
      ),
      const Comment(id: 'c2', authorId: 'uid-1', authorUsername: 'filiz', text: 'Teşekkürler!'),
    ]
    ..banner.banner = const HomeBanner(
      title: 'Eurovision Song Contest — Grand Final canlı yayını',
      year: 2022,
      imageUrl: '',
      isImageHidden: false,
    )
    ..notifications.inbox = [
      InboxItem(
        notification: const BeaconNotification(
          title: 'Danger: Storm Approaching the Southern Isles!',
          body: 'Güvenli bir yere geçin. Fırtına bu gece kıyıya ulaşacak, '
              'limandaki tekneleri bağlayın.',
          isHighPriority: true,
          id: 'm1',
        ),
        receivedAt: DateTime(2026, 12, 18, 9),
      ),
      InboxItem(
        notification: const BeaconNotification(
          title: 'Yeni gönderi',
          body: 'Topluluğa göz at.',
          postId: 'p1',
          id: 'm2',
        ),
        receivedAt: DateTime(2026, 12, 17),
        isRead: true,
      ),
    ];
  return repos;
}

/// Ekran adı → ekranı kuran fonksiyon (her koşulda yeniden kurulur).
final Map<String, Widget Function()> _signedInScreens = {
  'Ana sayfa': () => const FeedPage(),
  'Keşfet': () => const ExplorePage(),
  'Gönderi oluştur': () => const CreatePostPage(),
  'Gönderi detayı ve yorumlar': () => const PostDetailPage(postId: 'p1'),
  'Kendi profilim': () => const ProfilePage(uid: 'uid-1'),
  'Başkasının profili': () => const ProfilePage(uid: 'uid-2'),
  'Profili düzenle': () => const EditProfilePage(profile: _profile),
  'Bildirimler': () => const NotificationsPage(),
  'Ayarlar': () => const SettingsPage(),
  'Takım maskotu': () => const MascotPage(),
  'Maskot detayı': () => const MascotDetailPage(
    mascot: Mascot(
      id: 'm1',
      ownerId: 'uid-1',
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/bananatreecommunity/o/'
          'mascots%2Fuid-1%2Fm1?alt=media&token=00000000-0000-0000-0000-000000000000',
      storagePath: 'mascots/uid-1/m1',
    ),
  ),
  'Geliştirici araçları': () => const DeveloperPage(),
  'E-posta doğrulama': () => const VerifyEmailPage(),
};

final Map<String, Widget Function()> _signedOutScreens = {
  'Açılış': () => const SplashPage(),
  'Kayıt': () => const RegisterPage(),
  'Giriş': () => const LoginPage(),
  'Şifremi unuttum': () => const ForgotPasswordPage(),
  'E-posta linkiyle giriş': () => const EmailLinkPage(),
};

void main() {
  for (final condition in screenConditions) {
    group(condition.name, () {
      _signedInScreens.forEach((name, build) {
        testWidgets('$name (veriyle)', (tester) async {
          await expectCleanLayout(
            tester,
            condition,
            build(),
            repositories: _withData(),
          );
        });
      });

      // Boş durumlar ayrı tasarlandı; onlar da taşmamalı.
      for (final name in ['Ana sayfa', 'Keşfet', 'Kendi profilim', 'Bildirimler']) {
        testWidgets('$name (boş)', (tester) async {
          await expectCleanLayout(tester, condition, _signedInScreens[name]!());
        });
      }

      _signedOutScreens.forEach((name, build) {
        testWidgets(name, (tester) async {
          await expectCleanLayout(tester, condition, build(), signedIn: false);
        });
      });

      testWidgets('Alt menü (okunmamış rozetiyle)', (tester) async {
        await expectCleanLayout(
          tester,
          condition,
          Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: AppBottomNavigationBar(
              current: AppTab.notifications,
              unreadNotifications: 12,
              onSelected: (_) {},
            ),
          ),
        );
      });
    });
  }
}
