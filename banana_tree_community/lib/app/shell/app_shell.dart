import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_routes.dart';
import '../../features/notifications/domain/entities/inbox_item.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import 'app_bottom_navigation_bar.dart';

/// Alt menülü iskelet. Sekmeler StatefulShellRoute dalları olduğu için
/// IndexedStack içinde yaşar: sekme değişince kaydırma konumu ve Cubit'ler
/// korunur, sayfa baştan kurulmaz.
///
/// Dal sırası (router.dart): 0 Ana sayfa, 1 Keşfet, 2 Bildirimler, 3 Profil.
/// "Oluştur" dal değil; alt menüde ortada duran bir eylem.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _branchTabs = [
    AppTab.home,
    AppTab.explore,
    AppTab.notifications,
    AppTab.profile,
  ];

  AppTab get _currentTab => _branchTabs[navigationShell.currentIndex];

  void _onSelected(BuildContext context, AppTab tab) {
    if (tab == AppTab.create) {
      context.push(AppRoutes.createPost);
      return;
    }
    // Bildirimler sekmesinden ayrılırken görülenleri okundu say.
    if (_currentTab == AppTab.notifications && tab != AppTab.notifications) {
      context.read<NotificationsCubit>().markAllRead();
    }
    final branch = _branchTabs.indexOf(tab);
    navigationShell.goBranch(
      branch,
      // Zaten seçili sekmeye dokunmak o sekmenin başına döndürür.
      initialLocation: branch == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHome = navigationShell.currentIndex == 0;

    return PopScope(
      // Android geri tuşu: başka sekmedeysen önce Ana sayfaya dön,
      // Ana sayfadaysan uygulamadan çık.
      canPop: isHome,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onSelected(context, AppTab.home);
      },
      child: Scaffold(
        // Klavyeye göre küçülmeyi sekme sayfalarının kendi Scaffold'ları
        // yapar. İkisi birden yaparsa gövde klavye yüksekliğinin iki katı
        // küçülür (iç içe Scaffold sorunu).
        resizeToAvoidBottomInset: false,
        body: navigationShell,
        bottomNavigationBar: BlocSelector<NotificationsCubit, List<InboxItem>, int>(
          selector: (items) => items.where((item) => !item.isRead).length,
          builder: (context, unread) => AppBottomNavigationBar(
            current: _currentTab,
            unreadNotifications: unread,
            onSelected: (tab) => _onSelected(context, tab),
          ),
        ),
      ),
    );
  }
}
