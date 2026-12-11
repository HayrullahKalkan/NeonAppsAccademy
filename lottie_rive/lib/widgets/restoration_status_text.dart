import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lottie_rive/cubit/restoration_cubit.dart';
import 'package:lottie_rive/cubit/restoration_state.dart';
import 'package:lottie_rive/models/restoration_status.dart';

class RestorationStatusText extends StatelessWidget {
  const RestorationStatusText({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RestorationCubit, RestorationState, RestorationStatus>(
      selector: (state) => state.status,
      builder: (context, status) {
        return Center(
          child: Text(
            status.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: status == RestorationStatus.completed
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
        );
      },
    );
  }
}

extension _RestorationStatusMessage on RestorationStatus {
  String get message {
    switch (this) {
      case RestorationStatus.initial:
        return 'Ready to restore';

      case RestorationStatus.running:
        return 'Restoring historical photograph...';

      case RestorationStatus.paused:
        return 'Restoration paused';

      case RestorationStatus.completed:
        return 'Restoration completed successfully';
    }
  }
}
