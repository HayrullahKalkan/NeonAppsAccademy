import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../core/ads/ad_service.dart';
import '../widgets/ad_banner.dart';
import '../widgets/mystic_background.dart';
import '../widgets/premium_card.dart';
import 'premium_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AdService _ads = AdService();

  @override
  void initState() {
    super.initState();
    _ads.loadRewarded();
  }

  void _watchRewarded() {
    _ads.showRewarded(
      onRewardEarned: () {
        if (!mounted) return;
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const PremiumScreen()));
      },
      onNotEarned: () => _showMessage('Reklam tamamlanmadı. Ödül verilmedi.'),
      onUnavailable: () => _showMessage('Reklam şu anda hazır değil.'),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _ads.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'LILITH / QUEST',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.auto_awesome_rounded, color: AppColors.gold),
          ),
        ],
      ),
      body: MysticBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            children: [
              const Text(
                'BÖLÜM 01  •  KUTSAL GÖREV',
                style: TextStyle(
                  color: AppColors.gold,
                  letterSpacing: 2,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Hoş geldin, Kahraman!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Karanlığa karşı ilk zaferini kazandın. Sıradaki bölüm seni bekliyor.',
                style: TextStyle(color: AppColors.muted, height: 1.5),
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.outline),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: AppColors.gold,
                      size: 34,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'İlk görev tamamlandı',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Ana sayfaya ulaştın. Banner reklam altta gösteriliyor.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: _ads,
                builder: (context, _) {
                  return PremiumCard(
                    isReady: _ads.isRewardedReady,
                    isLoading: _ads.isRewardedLoading,
                    onWatchAd: _watchRewarded,
                    onRetry: _ads.loadRewarded,
                  );
                },
              ),
              const SizedBox(height: 26),
              const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Bu uygulama Google test reklamları ile çalışır.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AdBanner(),
    );
  }
}
