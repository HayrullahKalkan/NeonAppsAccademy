import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

/// Daring Duck: "verify email" ekranı (bağlantıyı gönder butonu dahil).
class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthFormCubit.of(context.read<AuthRepository>()),
      child: const _VerifyEmailView(),
    );
  }
}

class _VerifyEmailView extends StatelessWidget {
  const _VerifyEmailView();

  @override
  Widget build(BuildContext context) {
    final email = context.select((AuthCubit c) => c.state.user?.email ?? '');

    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: showAuthFeedback,
      builder: (context, state) {
        final form = context.read<AuthFormCubit>();
        return AuthScaffold(
          title: 'E-postanı doğrula',
          subtitle:
              '$email adresine bir doğrulama bağlantısı gönderdik. '
              'Bağlantıya tıkladıktan sonra aşağıdaki butona bas.',
          children: [
            PrimaryButton(
              label: 'Doğruladım, devam et',
              isLoading: state.isLoading,
              onPressed: form.checkEmailVerified,
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: state.isLoading ? null : form.resendVerification,
              icon: const Icon(Icons.forward_to_inbox_outlined),
              label: const Text('Doğrulama bağlantısını gönder'),
            ),
            const SizedBox(height: AppSpacing.xl),
            TextButton(
              onPressed: () => context.read<AuthCubit>().logout(),
              child: const Text('Farklı bir hesapla giriş yap'),
            ),
          ],
        );
      },
    );
  }
}
