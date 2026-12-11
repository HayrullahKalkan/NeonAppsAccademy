import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aqualis'),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<CoralCubit, CoralState>(
          builder: (context, state) {
            switch (state.status) {
              case CoralStatus.initial:
              case CoralStatus.loading:
                return const Center(child: CircularProgressIndicator());

              case CoralStatus.failure:
                return Center(
                  child: TextButton(
                    onPressed: () {
                      context.read<CoralCubit>().loadFragments();
                    },
                    child: Text(state.errorMessage ?? 'Try again'),
                  ),
                );

              case CoralStatus.success:
                return Center(
                  child: Text('Total Fragments: ${state.totalCount}'),
                );
            }
          },
        ),
      ),
    );
  }
}
