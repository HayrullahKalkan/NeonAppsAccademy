import 'package:flutter/material.dart';

import 'empty_state_widget.dart';

/// Hata durumu; varsa "Tekrar dene" eylemiyle. Görünümü boş durumla aynı
/// olsun diye EmptyStateWidget'ı kullanır (ayrı bir tasarım yazmıyoruz).
class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final onRetry = this.onRetry;
    return EmptyStateWidget(
      icon: Icons.cloud_off_outlined,
      title: 'Bir sorun oluştu',
      message: message,
      action: onRetry == null
          ? null
          : OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar dene'),
            ),
    );
  }
}
