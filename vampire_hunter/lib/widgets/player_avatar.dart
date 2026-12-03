import 'package:flutter/material.dart';

class PlayerAvatar extends StatelessWidget {
  final double size;
  final bool useHero;

  const PlayerAvatar({super.key, this.size = 60, this.useHero = false});

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.redAccent, width: 2),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/player.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return ColoredBox(
              color: const Color(0xFF702B40),
              child: Icon(Icons.person, size: size * 0.6, color: Colors.white),
            );
          },
        ),
      ),
    );

    return useHero ? Hero(tag: 'player_avatar', child: avatar) : avatar;
  }
}
