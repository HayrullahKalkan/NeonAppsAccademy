import 'package:flutter/material.dart';

import '../widgets/fragment_form_body.dart';

class FragmentFormScreen extends StatelessWidget {
  final bool isEditing;

  const FragmentFormScreen({super.key, required this.isEditing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Fragment' : 'New Fragment')),
      body: const SafeArea(top: false, child: FragmentFormBody()),
    );
  }
}
