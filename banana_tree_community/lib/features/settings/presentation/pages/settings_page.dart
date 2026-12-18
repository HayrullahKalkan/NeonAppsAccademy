import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../widgets/settings_section_title.dart';

/// Ayarlar. Sadece gerçekten var olan şeyleri gösterir: tema seçimi ya da
/// bildirim anahtarları uygulamada olmadığı için burada da yok.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Çıkış yapılsın mı?',
      message: 'Hesap oluşturma ekranına döneceksin.',
      confirmLabel: 'Çıkış yap',
    );
    // Router oturum değişikliğini görüp kayıt ekranına yönlendirir.
    if (confirmed) await authCubit.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    final errorTitleStyle = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(color: AppColors.error);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          const SettingsSectionTitle('Hesap'),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('E-posta'),
            subtitle: Text(user?.email ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.alternate_email),
            title: const Text('Kullanıcı adı'),
            subtitle: Text(user?.username ?? ''),
          ),
          if (user?.isTeamMember ?? false)
            const ListTile(
              leading: Icon(Icons.verified_outlined),
              title: Text('NeonApps takım üyesi'),
            ),
          const Divider(),
          const SettingsSectionTitle('Topluluk'),
          ListTile(
            leading: const Icon(Icons.pets_outlined),
            title: const Text('Takım maskotu'),
            subtitle: const Text('Maskot fotoğrafı yükle ve indir'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.mascot),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Bildirimler'),
            subtitle: Text(
              'Topluluk duyuruları tüm üyelere gönderilir. '
              'Bildirim iznini cihazının ayarlarından değiştirebilirsin.',
            ),
          ),
          const Divider(),
          const SettingsSectionTitle('Uygulama'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Banana Tree Community'),
            subtitle: Text('Neon Apps Academy · Firebase görevleri'),
          ),
          // Crashlytics test butonları sadece debug derlemede.
          if (AppConfig.showDeveloperTools)
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: const Text('Geliştirici araçları'),
              subtitle: const Text('Crashlytics testi, FCM token'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.developer),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text('Çıkış yap', style: errorTitleStyle),
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
