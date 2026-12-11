import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import 'custom_primary_button.dart';

class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.isReady,
    required this.isLoading,
    required this.onWatchAd,
    required this.onRetry,
  });

  final bool isReady;
  final bool isLoading;
  final VoidCallback onWatchAd;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF30224C), Color(0xFF1B1530)],
        ),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.gold,
                size: 34,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'PREMIUM',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Gizli Tapınağı Aç',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bir ödüllü reklam izle, premium bölüme erişim kazan.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 22),
          CustomPrimaryButton(
            label: isReady ? 'Reklam İzle ve Kilidi Aç' : 'Reklam Hazırlanıyor',
            icon: Icons.play_circle_outline_rounded,
            onPressed: isReady ? onWatchAd : null,
            isLoading: isLoading,
          ),
          if (!isReady && !isLoading) ...[
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: onRetry,
                child: const Text('Yeniden dene'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
