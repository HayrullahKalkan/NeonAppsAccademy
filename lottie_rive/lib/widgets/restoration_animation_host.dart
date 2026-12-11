import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';
import 'package:lottie_rive/models/restoration_status.dart';
import 'package:lottie_rive/widgets/restoration_animation.dart';

class RestorationAnimationHost extends StatefulWidget {
  const RestorationAnimationHost({super.key});

  @override
  State<RestorationAnimationHost> createState() =>
      _RestorationAnimationHostState();
}

class _RestorationAnimationHostState extends State<RestorationAnimationHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final RestorationCubit _cubit;

  static const Duration _duration = Duration(seconds: 20);

  @override
  void initState() {
    super.initState();

    _cubit = context.read<RestorationCubit>();

    _controller = AnimationController(
      vsync: this,
      duration: _duration,
      value: _cubit.state.progress,
    );

    _controller.addListener(_onAnimationUpdate);

    if (_cubit.state.isRunning) {
      _controller.forward();
    }
  }

  void _onAnimationUpdate() {
    if (_cubit.isClosed || !_cubit.state.isRunning) {
      return;
    }

    _cubit.updateProgress(_controller.value);
  }

  void _onStatusChanged(RestorationState state) {
    switch (state.status) {
      case RestorationStatus.initial:
        _controller.reset();
        break;

      case RestorationStatus.running:
        _controller.forward(from: state.progress);
        break;

      case RestorationStatus.paused:
        _controller.stop();
        _controller.value = state.progress;
        break;

      case RestorationStatus.completed:
        _controller.stop();
        _controller.value = 1.0;
        break;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onAnimationUpdate);
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RestorationCubit, RestorationState>(
      listenWhen: (previous, current) => previous.status != current.status,

      listener: (_, state) {
        _onStatusChanged(state);
      },

      child: RestorationAnimation(controller: _controller),
    );
  }
}
