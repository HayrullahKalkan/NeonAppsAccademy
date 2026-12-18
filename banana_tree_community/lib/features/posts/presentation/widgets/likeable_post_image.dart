import 'package:flutter/material.dart';

import '../../../../core/widgets/app_network_image.dart';
import '../../domain/entities/post.dart';

/// Gönderi görseli; çift dokunuşta beğenir ve büyüyüp sönen bir kalp gösterir.
class LikeablePostImage extends StatefulWidget {
  const LikeablePostImage({
    super.key,
    required this.post,
    required this.onDoubleTap,
  });

  final Post post;
  final VoidCallback onDoubleTap;

  @override
  State<LikeablePostImage> createState() => _LikeablePostImageState();
}

class _LikeablePostImageState extends State<LikeablePostImage>
    with SingleTickerProviderStateMixin {
  static const _heartSize = 96.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// Kalp: hızla büyür, hafifçe geri oturur, bir süre durur.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.1), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  /// Görünür olur, bekler, söner.
  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    widget.onDoubleTap();
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _handleDoubleTap,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              url: widget.post.imageUrl,
              semanticLabel: '${widget.post.authorUsername} gönderisi',
            ),
            Center(
              child: FadeTransition(
                opacity: _opacity,
                child: ScaleTransition(
                  scale: _scale,
                  child: const Icon(
                    Icons.favorite,
                    size: _heartSize,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 12, color: Colors.black26)],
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
