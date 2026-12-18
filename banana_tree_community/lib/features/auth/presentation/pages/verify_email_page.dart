import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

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
            LoadingButton(
              label: 'Doğruladım, devam et',
              isLoading: state.isLoading,
              onPressed: form.checkEmailVerified,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: state.isLoading ? null : form.resendVerification,
              child: const Text('Bağlantıyı tekrar gönder'),
            ),
            const SizedBox(height: 24),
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
