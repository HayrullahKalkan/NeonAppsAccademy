import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'create_nav_icon.dart';

/// Alt menüdeki yerler. Sıra = ekrandaki sıra.
enum AppTab { home, explore, create, notifications, profile }

/// Beş hedefli alt menü. "Oluştur" bir sekme değil, eylem: seçili hâle
/// gelmez, tam ekran sayfa açar. Bu yüzden görsel olarak da ayrışıyor.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.current,
    required this.unreadNotifications,
    required this.onSelected,
  });

  final AppTab current;
  final int unreadNotifications;
  final ValueChanged<AppTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: NavigationBar(
        height: 64,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        selectedIndex: current.index,
        onDestinationSelected: (index) => onSelected(AppTab.values[index]),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Ana sayfa',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.saved_search),
            label: 'Keşfet',
          ),
          const NavigationDestination(
            icon: CreateNavIcon(),
            label: 'Gönderi oluştur',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text('$unreadNotifications'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text('$unreadNotifications'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Bildirimler',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
