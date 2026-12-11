import 'package:flutter/material.dart';

import '../widgets/task_home_body.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskMaster'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.assignment_turned_in_outlined),
          ),
        ],
      ),
      body: const SafeArea(top: false, child: TaskHomeBody()),
      floatingActionButton: const NewTaskButton(),
    );
  }
}
