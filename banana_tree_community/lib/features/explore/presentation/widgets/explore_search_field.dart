import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/user_search_cubit.dart';

/// Keşfet'in üst çubuğundaki arama kutusu. Her değişikliği Cubit'e iletir;
/// aramayı ne zaman yapacağına (gecikmeli) Cubit karar verir.
class ExploreSearchField extends StatefulWidget {
  const ExploreSearchField({super.key});

  @override
  State<ExploreSearchField> createState() => _ExploreSearchFieldState();
}

class _ExploreSearchFieldState extends State<ExploreSearchField> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() {
    _query.clear();
    context.read<UserSearchCubit>().queryChanged('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = context.select(
      (UserSearchCubit c) => c.state.isSearching,
    );

    return TextField(
      controller: _query,
      onChanged: context.read<UserSearchCubit>().queryChanged,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      decoration: InputDecoration(
        hintText: 'Kullanıcı adıyla ara',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: isSearching
            ? IconButton(
                tooltip: 'Aramayı temizle',
                icon: const Icon(Icons.close),
                onPressed: _clear,
              )
            : null,
        isDense: true,
      ),
    );
  }
}
