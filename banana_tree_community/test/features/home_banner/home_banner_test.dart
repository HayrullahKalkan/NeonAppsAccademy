import 'package:banana_tree_community/features/home_banner/domain/entities/home_banner.dart';
import 'package:flutter_test/flutter_test.dart';

HomeBanner _banner({String imageUrl = 'https://x.test/a.jpg', bool hidden = false}) =>
    HomeBanner(
      title: 'Eurovision Song Contest',
      year: 2022,
      imageUrl: imageUrl,
      isImageHidden: hidden,
    );

void main() {
  test('isHidden false ve adres varsa görsel gösterilir', () {
    expect(_banner().showImage, isTrue);
  });

  test('isHidden true ise görsel gizlenir (Eurovision görevi)', () {
    expect(_banner(hidden: true).showImage, isFalse);
  });

  test('adres boşsa (varsayılan değer) görsel gösterilmez', () {
    expect(_banner(imageUrl: '').showImage, isFalse);
  });
}
