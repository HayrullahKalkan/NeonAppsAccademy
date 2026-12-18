import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../cubit/auth_form_cubit.dart';

/// Tüm giriş/kayıt ekranlarının ortak iskeleti: marka, başlık, form.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.showBackButton = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: showBackButton ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandMark(),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Uygulama logosu yerine geçen sade marka işareti.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: AppRadius.mdAll,
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.eco, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        const Text('Banana Tree', style: AppTypography.brand),
      ],
    );
  }
}

/// Form alanları arasındaki standart boşluk.
class AuthGap extends StatelessWidget {
  const AuthGap({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: AppSpacing.lg);
}

/// BlocListener'da kullanılır: mesaj varsa SnackBar gösterir.
void showAuthFeedback(BuildContext context, AuthFormState state) {
  final message = state.message;
  if (message == null) return;
  showAppSnackBar(
    context,
    message,
    isError: state.status == FormStatus.failure,
  );
}
