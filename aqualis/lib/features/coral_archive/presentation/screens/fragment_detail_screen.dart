import 'package:flutter/material.dart';

import '../../domain/entities/coral_fragment.dart';
import '../widgets/fragment_detail_actions.dart';
import '../widgets/fragment_detail_body.dart';

class FragmentDetailScreen extends StatelessWidget {
  final CoralFragment fragment;

  const FragmentDetailScreen({super.key, required this.fragment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Fragment'),
        actions: [FragmentDetailActions(fragment: fragment)],
      ),
      body: SafeArea(top: false, child: FragmentDetailBody(fragment: fragment)),
    );
  }
}
