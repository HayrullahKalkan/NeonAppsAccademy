import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ulfr_magic/core/theme/app_theme.dart';
import 'package:ulfr_magic/features/cubit/spell_cubit.dart';
import 'package:ulfr_magic/features/screens/spell_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const UlfrMagicApp());
}

class UlfrMagicApp extends StatelessWidget {
  const UlfrMagicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SpellCubit(),
      child: MaterialApp(
        title: "Ulfr's Magic",
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SpellScreen(),
      ),
    );
  }
}
