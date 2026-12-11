import 'package:flutter/material.dart';

import '../widgets/citizen_list_body.dart';

class CitizenListScreen extends StatelessWidget {
  const CitizenListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ASGARD',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              Text('Citizen Registry', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.shield_outlined),
          ),
        ],
      ),

      body: const SafeArea(top: false, bottom: false, child: CitizenListBody()),
      bottomNavigationBar: const SafeArea(
        top: false,
        minimum: EdgeInsets.all(20),
        child: RegisterCitizenButton(),
      ),
    );
  }
}
