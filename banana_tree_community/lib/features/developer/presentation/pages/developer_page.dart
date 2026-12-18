import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/crash/crash_reporter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../widgets/fcm_token_card.dart';

/// Martian Crashlytics + Etheria test araçları. Sadece debug/profile
/// derlemede vardır (router'da AppConfig.showDeveloperTools).
class DeveloperPage extends StatelessWidget {
  const DeveloperPage({super.key});

  Future<void> _confirmAndCrash(BuildContext context) async {
    final reporter = context.read<CrashReporter>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Uygulamayı çökert?',
      message:
          'Uygulama hemen kapanacak. Çökme raporu, uygulamayı '
          'TEKRAR AÇTIĞINDA Firebase\'e gönderilir.',
      confirmLabel: 'Çökert',
      isDestructive: true,
    );
    if (confirmed) reporter.testCrash();
  }

  Future<void> _sendNonFatal(BuildContext context) async {
    await context.read<CrashReporter>().recordError(
      StateError('Geliştirici ekranından gönderilen test hatası'),
      StackTrace.current,
      reason: 'Non-fatal test',
    );
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      'Non-fatal hata kaydedildi. Uygulama yeniden açıldığında gönderilecek.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Geliştirici araçları')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.mdAll,
            ),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Bu ekran sadece debug ve profile derlemelerinde vardır. '
                'Release derlemesinde uygulamaya hiç eklenmez.',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Görev: uygulamayı çökertecek buton
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onPrimary,
            ),
            onPressed: () => _confirmAndCrash(context),
            icon: const Icon(Icons.dangerous_outlined),
            label: const Text('Uygulamayı çökert (fatal crash)'),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => _sendNonFatal(context),
            icon: const Icon(Icons.bug_report_outlined),
            label: const Text('Non-fatal hata gönder'),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const FcmTokenCard(),
        ],
      ),
    );
  }
}
