import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app/app_theme.dart';
import '../core/ads/ad_unit_ids.dart';

/// Banner kendi yaşam döngüsünü yönetir; ekranları kirletmez.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _banner;
  bool _loaded = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    final ad = BannerAd(
      adUnitId: AdUnitIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner yüklenemedi: $error');
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _banner = null;
            _failed = true;
          });
        },
      ),
    );
    _banner = ad;
    ad.load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'REKLAM ALANI',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: AdSize.banner.height.toDouble(),
              child: _loaded && banner != null
                  ? Center(
                      child: SizedBox(
                        width: banner.size.width.toDouble(),
                        height: banner.size.height.toDouble(),
                        child: AdWidget(ad: banner),
                      ),
                    )
                  : Center(
                      child: Text(
                        _failed ? 'Banner şu anda gösterilemiyor.' : 'Banner yükleniyor…',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}