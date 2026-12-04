import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';
import 'package:lottie_rive/models/restoration_status.dart';

import 'package:lottie_rive/widgets/restoration_animation.dart';
import 'package:lottie_rive/widgets/restoration_controls.dart';
import 'package:lottie_rive/widgets/restoration_images.dart';
import 'package:lottie_rive/widgets/restoration_progress.dart';

class RestorationScreen extends StatefulWidget {
  const RestorationScreen({super.key});

  @override
  State<RestorationScreen> createState() => _RestorationScreenState();
}

class _RestorationScreenState extends State<RestorationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final RestorationCubit _cubit;

  static const Duration _restorationDuration = Duration(seconds: 20);

  @override
  void initState() {
    super.initState();

    _cubit = context.read<RestorationCubit>();

    _controller = AnimationController(
      vsync: this,
      duration: _restorationDuration,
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
      listener: (context, state) {
        _onStatusChanged(state);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Normandy Archives'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HISTORICAL ARCHIVE',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 3,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Normandy, 1944',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Restore the past. Preserve the history.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),

                const RestorationImage(),

                const SizedBox(height: 24),

                const RestorationProgress(),

                const SizedBox(height: 20),

                RestorationAnimation(controller: _controller),

                const _RestorationStatusText(),

                const SizedBox(height: 24),

                const RestorationControls(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RestorationStatusText extends StatelessWidget {
  const _RestorationStatusText();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RestorationCubit, RestorationState, RestorationStatus>(
      selector: (state) => state.status,
      builder: (context, status) {
        final String message;

        switch (status) {
          case RestorationStatus.initial:
            message = 'Ready to restore';
            break;

          case RestorationStatus.running:
            message = 'Restoring historical photograph...';
            break;

          case RestorationStatus.paused:
            message = 'Restoration paused';
            break;

          case RestorationStatus.completed:
            message = 'Restoration completed successfully';
            break;
        }

        return Center(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: status == RestorationStatus.completed
                  ? Colors.greenAccent
                  : Colors.grey,
              fontSize: 14,
            ),
          ),
        );
      },
    );
  }
}
