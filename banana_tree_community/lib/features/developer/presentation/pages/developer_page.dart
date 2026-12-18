import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/crash/crash_reporter.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../notifications/domain/repositories/notification_repository.dart';

class DeveloperPage extends StatelessWidget {
  const DeveloperPage({super.key});

  Future<void> _confirmAndCrash(BuildContext context) async {
    final reporter = context.read<CrashReporter>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Uygulamayı çökert?'),
        content: const Text(
          'Uygulama hemen kapanacak. Çökme raporu, uygulamayı '
          'TEKRAR AÇTIĞINDA Firebase\'e gönderilir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Çökert'),
          ),
        ],
      ),
    );

    if (confirmed == true) reporter.testCrash();
  }

  Future<void> _sendNonFatal(BuildContext context) async {
    final reporter = context.read<CrashReporter>();
    await reporter.recordError(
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Geliştirici araçları')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Card(
            color: colors.tertiaryContainer,
            child: const Padding(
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
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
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
          const _FcmTokenCard(),
        ],
      ),
    );
  }
}

/// Etheria testi: Console → Messaging → "Send test message" bu token'ı ister.
/// Altyapı aracı olduğu için usecase yerine repository doğrudan kullanılıyor
/// (CrashReporter ile aynı gerekçe).
class _FcmTokenCard extends StatefulWidget {
  const _FcmTokenCard();

  @override
  State<_FcmTokenCard> createState() => _FcmTokenCardState();
}

class _FcmTokenCardState extends State<_FcmTokenCard> {
  late final Future<String?> _token;

  @override
  void initState() {
    super.initState();
    // build içinde çağırsaydık her yeniden çizimde token tekrar istenirdi;
    // ayrıca Provider, build sırasında context.read kullanımına izin vermez.
    _token = context.read<NotificationRepository>().currentToken();
  }

  Future<void> _copy(String token) async {
    await Clipboard.setData(ClipboardData(text: token));
    if (!mounted) return;
    showAppSnackBar(context, 'FCM token panoya kopyalandı');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: FutureBuilder<String?>(
          future: _token,
          builder: (context, snapshot) {
            final token = snapshot.data;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bu cihazın FCM token\'ı', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                if (snapshot.connectionState != ConnectionState.done)
                  const LinearProgressIndicator()
                else if (token == null)
                  const Text(
                    'Token alınamadı. Bildirim iznini ve internet bağlantısını kontrol et.',
                  )
                else ...[
                  SelectableText(
                    token,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _copy(token),
                      icon: const Icon(Icons.copy),
                      label: const Text('Kopyala'),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
