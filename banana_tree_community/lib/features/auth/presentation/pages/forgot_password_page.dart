import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthFormCubit.of(context.read<AuthRepository>()),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: (context, state) {
        showAuthFeedback(context, state);
        if (state.status == FormStatus.success) context.pop();
      },
      builder: (context, state) => AuthScaffold(
        showBackButton: true,
        title: 'Şifreni mi unuttun?',
        subtitle: 'E-posta adresini yaz, sana sıfırlama bağlantısı gönderelim.',
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-posta',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 24),
          LoadingButton(
            label: 'Bağlantı gönder',
            isLoading: state.isLoading,
            onPressed: () =>
                context.read<AuthFormCubit>().resetPassword(_email.text),
          ),
        ],
      ),
    );
  }
}
