import 'dart:async';

import 'package:banana_tree_community/features/posts/presentation/cubit/post_like_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_post_repository.dart';

void main() {
  late FakePostRepository repository;
  late PostLikeCubit cubit;

  setUp(() {
    repository = FakePostRepository();
    cubit = PostLikeCubit.of(repository, postId: 'p1', uid: 'u1');
  });

  tearDown(() => cubit.close());

  test('sunucudaki beğeni durumunu yansıtır', () async {
    repository.likeController.add(true);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.isLiked, isTrue);
  });

  test('iyimser güncelleme: kalp hemen dolar, sayı +1 görünür', () async {
    repository.setLikeGate = Completer<void>();
    final pending = cubit.toggle(4);

    expect(cubit.state.isLiked, isTrue);
    expect(cubit.state.isBusy, isTrue);
    expect(cubit.state.displayCount(4), 5); // sunucu henüz güncellemedi
    expect(cubit.state.displayCount(5), 5); // sunucu güncelledi: gerçeği göster

    repository.setLikeGate!.complete();
    await pending;
    expect(cubit.state.isBusy, isFalse);
    expect(repository.setLikeCalls, [true]);
  });

  test('işlem başarısızsa eski hâline döner ve mesaj verir', () async {
    repository.failSetLike = true;
    await cubit.toggle(3);

    expect(cubit.state.isLiked, isFalse);
    expect(cubit.state.displayCount(3), 3);
    expect(cubit.state.message, isNotNull);
  });

  test('çift dokunma beğenilmiş gönderinin beğenisini geri almaz', () async {
    repository.likeController.add(true);
    await Future<void>.delayed(Duration.zero);

    await cubit.like(10);
    expect(repository.setLikeCalls, isEmpty);
    expect(cubit.state.isLiked, isTrue);
  });

  test('sayı sıfırın altına inmez', () async {
    repository.likeController.add(true);
    await Future<void>.delayed(Duration.zero);
    repository.setLikeGate = Completer<void>();
    final pending = cubit.toggle(0);
    expect(cubit.state.displayCount(0), 0);
    repository.setLikeGate!.complete();
    await pending;
  });
}
