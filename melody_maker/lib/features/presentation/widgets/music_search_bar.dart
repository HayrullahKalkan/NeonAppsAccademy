import 'package:flutter/material.dart';

class MusicSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const MusicSearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Search songs, artists...',
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }
}
