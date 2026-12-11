import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/coral_cubit.dart';
import '../cubit/coral_state.dart';

class FragmentSearchField extends StatefulWidget {
  const FragmentSearchField({super.key});

  @override
  State<FragmentSearchField> createState() => _FragmentSearchFieldState();
}

class _FragmentSearchFieldState extends State<FragmentSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: context.read<CoralCubit>().state.keyword,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CoralCubit, CoralState>(
      listenWhen: (previous, current) => previous.keyword != current.keyword,
      listener: (context, state) {
        if (_controller.text != state.keyword) {
          _controller.value = TextEditingValue(
            text: state.keyword,
            selection: TextSelection.collapsed(offset: state.keyword.length),
          );
        }
      },
      child: TextField(
        controller: _controller,
        onChanged: context.read<CoralCubit>().searchFragments,
        decoration: InputDecoration(
          hintText: 'Search memory fragments...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            onPressed: () {
              _controller.clear();
              context.read<CoralCubit>().searchFragments('');
            },
            icon: const Icon(Icons.close),
            tooltip: 'Clear search',
          ),
        ),
      ),
    );
  }
}
