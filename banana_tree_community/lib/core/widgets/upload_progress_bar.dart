import 'package:flutter/material.dart';

/// AppBar'ın altında ince yükleme çubuğu (AppBar.bottom'a verilir).
class UploadProgressBar extends StatelessWidget implements PreferredSizeWidget {
  const UploadProgressBar({super.key, required this.progress});

  /// 0.0 – 1.0
  final double progress;

  static const _height = 3.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: LinearProgressIndicator(value: progress),
    );
  }
}
