import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/crash/crash_reporter.dart';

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
    final messenger = ScaffoldMessenger.of(context);

    await reporter.recordError(
      StateError('Geliştirici ekranından gönderilen test hatası'),
      StackTrace.current,
      reason: 'Non-fatal test',
    );

    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Non-fatal hata kaydedildi. Uygulama yeniden açıldığında gönderilecek.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Geliştirici araçları 🛠️')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            color: colors.tertiaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Bu ekran sadece debug ve profile derlemelerinde vardır. '
                'Release derlemesinde uygulamaya hiç eklenmez.',
              ),
            ),
          ),
          const SizedBox(height: 24),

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
          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () => _sendNonFatal(context),
            icon: const Icon(Icons.bug_report_outlined),
            label: const Text('Non-fatal hata gönder'),
          ),
        ],
      ),
    );
  }
}
