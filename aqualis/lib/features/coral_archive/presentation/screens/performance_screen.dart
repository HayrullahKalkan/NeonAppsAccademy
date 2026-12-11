import 'package:flutter/material.dart';

import '../widgets/performance_controls.dart';

class PerformanceScreen extends StatelessWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Archive Performance')),
      body: const SafeArea(top: false, child: PerformanceControls()),
    );
  }
}
