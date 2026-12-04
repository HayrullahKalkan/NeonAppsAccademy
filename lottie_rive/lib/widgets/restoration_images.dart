import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';

class RestorationImage extends StatelessWidget {
  const RestorationImage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RestorationCubit, RestorationState, double>(
      selector: (state) => state.blur,
      builder: (context, blur) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            enabled: blur > 0,
            child: Image.asset(
              'assets/images/normandy.jpg',
              width: double.infinity,
              height: 240,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}
