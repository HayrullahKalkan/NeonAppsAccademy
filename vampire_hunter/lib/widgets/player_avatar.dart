import 'package:flutter/material.dart';

class PlayerAvatar extends StatelessWidget {
  final double size;

  const PlayerAvatar({super.key, this.size = 55});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'player_avatar',
      child: Container(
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
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFF702B40),
                child: Icon(
                  Icons.person,
                  size: size * 0.6,
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
