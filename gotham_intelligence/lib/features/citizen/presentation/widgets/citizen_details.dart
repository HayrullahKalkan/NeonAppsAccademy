import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/citizen.dart';

import 'citizen_info_tile.dart';

class CitizenDetails extends StatelessWidget {
  final Citizen citizen;

  const CitizenDetails({super.key, required this.citizen});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          'PERSONAL INFORMATION',
          style: Theme.of(context).textTheme.labelLarge,
        ),

        const SizedBox(height: 12),

        Container(
          width: double.infinity,

          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),

          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),

          child: Column(
            children: [
              CitizenInfoTile(
                icon: Icons.person_outline,
                label: 'First Name',
                value: citizen.firstName,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.person_outline,
                label: 'Last Name',
                value: citizen.lastName,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.calendar_today_outlined,
                label: 'Age',
                value: '${citizen.age} years',
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.badge_outlined,
                label: 'Gender',
                value: citizen.gender,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.email_outlined,
                label: 'Email',
                value: citizen.email,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: citizen.phone,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.alternate_email,
                label: 'Username',
                value: citizen.username,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.cake_outlined,
                label: 'Birth Date',
                value: citizen.birthDate,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.water_drop_outlined,
                label: 'Blood Group',
                value: citizen.bloodGroup,
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.height,
                label: 'Height',
                value: '${citizen.height} cm',
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.monitor_weight_outlined,
                label: 'Weight',
                value: '${citizen.weight} kg',
              ),

              const Divider(),

              CitizenInfoTile(
                icon: Icons.visibility_outlined,
                label: 'Eye Color',
                value: citizen.eyeColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
