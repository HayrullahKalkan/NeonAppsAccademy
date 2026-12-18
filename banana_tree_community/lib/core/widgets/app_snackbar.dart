import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tek tip geri bildirim mesajı. Ekranlar SnackBar'ı tek tek kurmaz.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : null,
      ),
    );
}
