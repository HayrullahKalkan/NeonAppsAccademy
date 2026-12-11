import 'package:flutter/material.dart';

import '../widgets/archive_body.dart';
import '../widgets/performance_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.waves),
            SizedBox(width: 10),
            Flexible(child: Text('Aqualis', overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: const [OpenPerformanceButton()],
      ),
      body: const SafeArea(top: false, child: ArchiveBody()),
      floatingActionButton: const NewFragmentButton(),
    );
  }
}
