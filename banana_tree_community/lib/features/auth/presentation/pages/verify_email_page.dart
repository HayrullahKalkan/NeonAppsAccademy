import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_scaffold.dart';

/// Daring Duck: "verify email" ekranı (bağlantıyı gönder butonu dahil).
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final AuthFormCubit _form = AuthFormCubit.of(
    context.read<AuthRepository>(),
  );

  @override
  void dispose() {
    _form.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select((AuthCubit c) => c.state.user?.email ?? '');

    return BlocConsumer<AuthFormCubit, AuthFormState>(
      bloc: _form,
      listener: showAuthFeedback,
      builder: (context, state) => AuthScaffold(
        title: 'E-postanı doğrula',
        subtitle:
            '$email adresine bir doğrulama bağlantısı gönderdik. '
            'Bağlantıya tıkladıktan sonra aşağıdaki butona bas.',
        children: [
          PrimaryButton(
            label: 'Doğruladım, devam et',
            isLoading: state.isLoading,
            onPressed: _form.checkEmailVerified,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: state.isLoading ? null : _form.resendVerification,
            icon: const Icon(Icons.forward_to_inbox_outlined),
            label: const Text('Doğrulama bağlantısını gönder'),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextButton(
            onPressed: () => context.read<AuthCubit>().logout(),
            child: const Text('Farklı bir hesapla giriş yap'),
          ),
        ],
      ),
    );
  }
}
