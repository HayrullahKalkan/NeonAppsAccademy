import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coral_fragment.dart';
import '../../domain/repositories/coral_repository.dart';
import '../cubit/coral_cubit.dart';
import '../cubit/fragment_form_cubit.dart';
import '../screens/fragment_form_screen.dart';

Future<bool> openFragmentForm(
  BuildContext context, {
  CoralFragment? fragment,
}) async {
  final cubit = context.read<CoralCubit>();
  final repository = context.read<CoralRepository>();
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => FragmentFormCubit(repository, initialFragment: fragment),
        child: FragmentFormScreen(isEditing: fragment != null),
      ),
    ),
  );
  if (saved != true) return false;
  unawaited(cubit.loadFragments());
  return true;
}
