import 'package:flutter/material.dart';

import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_scaffold.dart';
import '../widgets/restoration_body.dart';

class RestorationScreen extends StatelessWidget {
  const RestorationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScaffold(
      appBar: CustomAppBar(title: 'Normandy Archives'),
      isScrollable: true,
      body: RestorationBody(),
    );
  }
}
