import 'package:flutter/material.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/citizen.dart';
import 'citizen_text_field.dart';

class CitizenForm extends StatefulWidget {
  final Citizen? citizen;
  final ValueChanged<Citizen> onSubmit;
  final bool isSaving;

  const CitizenForm({
    super.key,
    this.citizen,
    required this.onSubmit,
    required this.isSaving,
  });

  @override
  State<CitizenForm> createState() => _CitizenFormState();
}

class _CitizenFormState extends State<CitizenForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _surnameController;
  late final TextEditingController _ageController;
  late final TextEditingController _emailController;
  late final TextEditingController _occupationController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();

    final citizen = widget.citizen;

    _nameController = TextEditingController(text: citizen?.name ?? '');

    _surnameController = TextEditingController(text: citizen?.surname ?? '');

    _ageController = TextEditingController(text: citizen?.age.toString() ?? '');

    _emailController = TextEditingController(text: citizen?.email ?? '');

    _occupationController = TextEditingController(
      text: citizen?.occupation ?? '',
    );

    _cityController = TextEditingController(text: citizen?.city ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _cityController.dispose();

    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final citizen = Citizen(
      id: widget.citizen?.id,
      name: _nameController.text.trim(),
      surname: _surnameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      email: _emailController.text.trim(),
      occupation: _occupationController.text.trim(),
      city: _cityController.text.trim(),
    );

    widget.onSubmit(citizen);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CitizenTextField(
            controller: _nameController,
            label: 'First Name',
            hint: 'Enter first name',
            icon: Icons.person_outline,
            validator: Validators.requiredField,
            enabled: !widget.isSaving,
          ),
          const SizedBox(height: 16),
          CitizenTextField(
            controller: _surnameController,
            label: 'Last Name',
            hint: 'Enter last name',
            icon: Icons.badge_outlined,
            validator: Validators.requiredField,
            enabled: !widget.isSaving,
          ),
          const SizedBox(height: 16),
          CitizenTextField(
            controller: _ageController,
            label: 'Age',
            hint: 'Enter age',
            icon: Icons.cake_outlined,
            keyboardType: TextInputType.number,
            validator: Validators.age,
            enabled: !widget.isSaving,
          ),
          const SizedBox(height: 16),
          CitizenTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'Enter email address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
            enabled: !widget.isSaving,
          ),
          const SizedBox(height: 16),
          CitizenTextField(
            controller: _occupationController,
            label: 'Occupation',
            hint: 'Enter occupation',
            icon: Icons.work_outline,
            validator: Validators.requiredField,
            enabled: !widget.isSaving,
          ),
          const SizedBox(height: 16),
          CitizenTextField(
            controller: _cityController,
            label: 'City',
            hint: 'Enter city',
            icon: Icons.location_city_outlined,
            validator: Validators.requiredField,
            enabled: !widget.isSaving,
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: widget.isSaving ? null : _submit,
            icon: widget.isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(widget.isSaving ? 'Saving...' : 'Save Citizen'),
          ),
        ],
      ),
    );
  }
}
