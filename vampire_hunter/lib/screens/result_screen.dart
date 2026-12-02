import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vampire_hunter/cubit/maze_cubit.dart';
import 'package:vampire_hunter/screens/maze_screen.dart';
import 'package:vampire_hunter/screens/welcome_screen.dart';
import 'package:vampire_hunter/widgets/player_avatar.dart';

class ResultScreen extends StatelessWidget {
  final bool isWon;

  const ResultScreen({super.key, required this.isWon});

  @override
  Widget build(BuildContext context) {
    final Color resultColor = isWon ? Colors.amber : Colors.redAccent;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const PlayerAvatar(size: 110),

                  const SizedBox(height: 32),

                  Icon(
                    isWon ? Icons.emoji_events : Icons.dangerous_outlined,
                    size: 100,
                    color: resultColor,
                  ),

                  const SizedBox(height: 24),

                  Text(
                    isWon ? 'VICTORY' : 'GAME OVER',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: resultColor,
                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    isWon
                        ? 'Congratulations, you did it!'
                        : "You're trapped, try again!",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 48),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8C293E),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        context.read<MazeCubit>().restartGame();

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MazeScreen(),
                          ),
                        );
                      },
                      child: Text(
                        isWon ? 'PLAY AGAIN' : 'TRY AGAIN',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<MazeCubit>().restartGame();

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const WelcomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text('HOME'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
