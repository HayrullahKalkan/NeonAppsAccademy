import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lottie_rive/core/constants/app_assets.dart';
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
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ImageFiltered(
              enabled: blur > 0,
              imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Image.asset(
                AppAssets.normandyImage,
                fit: BoxFit.cover,
                semanticLabel: 'Historical photograph of Normandy',
                errorBuilder: (_, _, _) =>
                    const Center(child: Text('Photograph unavailable.')),
              ),
            ),
          ),
        );
      },
    );
  }
}
