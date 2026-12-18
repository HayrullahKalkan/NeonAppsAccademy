import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

/// Ayarlar. Sadece gerçekten var olan şeyleri gösterir: tema seçimi ya da
/// bildirim anahtarları uygulamada olmadığı için burada da yok.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Çıkış yapılsın mı?'),
        content: const Text('Hesap oluşturma ekranına döneceksin.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
    // Router oturum değişikliğini görüp kayıt ekranına yönlendirir.
    if (confirmed == true) await authCubit.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          const _SectionTitle('Hesap'),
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
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Profili düzenle'),
            trailing: const Icon(Icons.chevron_right),
            // Düzenleme sayfası güncel profil verisiyle açılmalı; bu yüzden
            // profil sekmesine yönlendiriyoruz (veri orada canlı).
            onTap: () => context.go(AppRoutes.profile),
          ),
          const Divider(),
          const _SectionTitle('Topluluk'),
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
          const _SectionTitle('Uygulama'),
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
            title: Text(
              'Çıkış yap',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.error),
            ),
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.lg,
        AppSpacing.screen,
        AppSpacing.xs,
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: AppColors.primary),
      ),
    );
  }
}
