import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gotham_intelligence/features/citizen/presentation/cubit/citizen_state.dart';

import '../../../../core/widgets/custom_app_bar.dart';

import '../cubit/citizen_cubit.dart';
import '../cubit/citizen_state.dart';

import '../widgets/citizen_header.dart';
import '../widgets/citizen_details.dart';
import '../widgets/citizen_loading.dart';
import '../widgets/citizen_error.dart';

class CitizenScreen extends StatelessWidget {
  const CitizenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'GOTHAM',
        subtitle: 'INTELLIGENCE SYSTEM',
        icon: Icons.shield_outlined,

        action: BlocSelector<CitizenCubit, CitizenState, bool>(
          selector: (state) => state is CitizenLoading,

          builder: (context, isLoading) {
            return IconButton(
              tooltip: 'Refresh citizen data',
              onPressed: isLoading
                  ? null
                  : () {
                      context.read<CitizenCubit>().fetchCitizen();
                    },
              icon: const Icon(Icons.refresh),
            );
          },
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<CitizenCubit, CitizenState>(
          builder: (context, state) {
            return switch (state) {
              CitizenInitial() => const CitizenLoadingView(),
              CitizenLoading() => const CitizenLoadingView(),
              CitizenSuccess(citizen: final citizen) => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CitizenHeader(citizen: citizen),
                    const SizedBox(height: 24),
                    CitizenDetails(citizen: citizen),
                    const SizedBox(height: 24),
                    Text(
                      'GOTHAM • CITIZEN INTELLIGENCE',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              CitizenError(message: final message) => CitizenErrorView(
                message: message,
                onRetry: () {
                  context.read<CitizenCubit>().fetchCitizen();
                },
              ),
            };
          },
        ),
      ),
    );
  }
}
