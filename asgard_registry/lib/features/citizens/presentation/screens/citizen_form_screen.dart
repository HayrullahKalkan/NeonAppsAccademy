import 'package:flutter/material.dart';

import '../../domain/entities/citizen.dart';
import '../widgets/citizen_form_body.dart';

class CitizenFormScreen extends StatelessWidget {
  final Citizen? citizen;

  const CitizenFormScreen({super.key, this.citizen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(citizen == null ? 'New Citizen' : 'Edit Citizen'),
      ),
      body: SafeArea(top: false, child: CitizenFormBody(citizen: citizen)),
    );
  }
}
