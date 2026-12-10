import 'package:flutter/material.dart';

class TaskSearchBar extends StatelessWidget {
  final String searchQuery;
  final ValueChanged<String> onChanged;

  const TaskSearchBar({
    super.key,
    required this.searchQuery,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: searchQuery,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Search tasks...',
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }
}
