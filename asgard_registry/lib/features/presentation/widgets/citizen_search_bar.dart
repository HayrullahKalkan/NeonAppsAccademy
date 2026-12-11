import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/citizen_cubit.dart';

class CitizenSearchBar extends StatelessWidget {
  const CitizenSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: context.read<CitizenCubit>().searchCitizens,
      decoration: const InputDecoration(
        hintText: 'Search citizens...',
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }
}
