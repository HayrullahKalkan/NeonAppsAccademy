import 'package:flutter/material.dart';

import '../../../../core/widgets/user_avatar.dart';

/// Profil düzenlemedeki büyük fotoğraf; yükleme sürerken etrafında ilerleme.
class EditableAvatar extends StatelessWidget {
  const EditableAvatar({
    super.key,
    required this.name,
    required this.photoUrl,
    required this.isUploading,
    required this.progress,
  });

  final String name;
  final String? photoUrl;
  final bool isUploading;
  final double progress;

  static const _avatarSize = 96.0;
  static const _ringSize = 104.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        UserAvatar(name: name, photoUrl: photoUrl, size: _avatarSize),
        if (isUploading)
          SizedBox.square(
            dimension: _ringSize,
            child: CircularProgressIndicator(value: progress, strokeWidth: 3),
          ),
      ],
    );
  }
}
