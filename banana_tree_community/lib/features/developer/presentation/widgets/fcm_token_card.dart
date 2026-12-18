import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/copyable_text_box.dart';
import '../../../notifications/domain/repositories/notification_repository.dart';

/// Etheria testi: Console → Messaging → "Send test message" bu token'ı ister.
/// Altyapı aracı olduğu için usecase yerine repository doğrudan kullanılıyor
/// (CrashReporter ile aynı gerekçe).
class FcmTokenCard extends StatefulWidget {
  const FcmTokenCard({super.key});

  @override
  State<FcmTokenCard> createState() => _FcmTokenCardState();
}

class _FcmTokenCardState extends State<FcmTokenCard> {
  // build içinde isteseydik her yeniden çizimde token tekrar istenirdi.
  late final Future<String?> _token = context
      .read<NotificationRepository>()
      .currentToken();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _token,
      builder: (context, snapshot) {
        final token = snapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bu cihazın FCM token\'ı',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (snapshot.connectionState != ConnectionState.done)
              const LinearProgressIndicator()
            else if (token == null)
              const Text(
                'Token alınamadı. Bildirim iznini ve internet bağlantısını '
                'kontrol et.',
              )
            else
              CopyableTextBox(
                text: token,
                copiedMessage: 'FCM token panoya kopyalandı',
              ),
          ],
        );
      },
    );
  }
}
