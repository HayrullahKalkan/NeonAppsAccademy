import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../core/ads/ad_service.dart';
import '../widgets/custom_primary_button.dart';
import '../widgets/mystic_background.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final AdService _ads = AdService();
  bool _entering = false;

  @override
  void initState() {
    super.initState();
    _ads.loadInterstitial();
  }

  void _enter() {
    if (_entering) return;
    setState(() => _entering = true);

    _ads.showInterstitial(
      onFinished: () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      },
    );
  }

  @override
  void dispose() {
    _ads.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MysticBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.gold,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'LILITH  /  QUEST',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 38),
                        child: Column(
                          children: [
                            Container(
                              height: 184,
                              width: 184,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surfaceLight,
                                border: Border.all(
                                  color: AppColors.purpleLight.withValues(
                                    alpha: 0.55,
                                  ),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 75,
                                    spreadRadius: 4,
                                    color: AppColors.purple.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.shield_moon_rounded,
                                size: 94,
                                color: AppColors.gold,
                              ),
                            ),
                            const SizedBox(height: 38),
                            const Text(
                              'DÜNYANIN KADERİ',
                              style: TextStyle(
                                letterSpacing: 3,
                                fontWeight: FontWeight.w700,
                                color: AppColors.gold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Senin Ellerinde',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Lilith\'in büyüsünü boz. Görevleri tamamla ve gizli tapınağın kapılarını aç.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 15,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          CustomPrimaryButton(
                            label: 'Maceraya Başla',
                            onPressed: _entering ? null : _enter,
                            isLoading: _entering,
                          ),
                          const SizedBox(height: 14),
                          AnimatedBuilder(
                            animation: _ads,
                            builder: (context, _) {
                              return Text(
                                _ads.isInterstitialReady
                                    ? 'Geçiş reklamı hazır'
                                    : 'Reklam hazır değilse doğrudan devam edilir',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
