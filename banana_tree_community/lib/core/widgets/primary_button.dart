import 'package:flutter/material.dart';

/// Ekranın ana eylemi. Yüklenirken devre dışı kalır ve gösterge döner.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Text(label);

    final onTap = isLoading ? null : onPressed;
    if (icon == null || isLoading) {
      return FilledButton(onPressed: onTap, child: child);
    }
    return FilledButton.icon(onPressed: onTap, icon: Icon(icon), label: child);
  }
}
