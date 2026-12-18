import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_scaffold.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final AuthFormCubit _form = AuthFormCubit.of(
    context.read<AuthRepository>(),
  );
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _form.close();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _form.login(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      bloc: _form,
      listener: showAuthFeedback,
      builder: (context, state) => AuthScaffold(
        title: 'Tekrar hoş geldin',
        subtitle: 'Hesabına giriş yap ve topluluğa katıl.',
        children: [
          AppTextField(
            controller: _email,
            label: 'E-posta',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            enabled: !state.isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: _password,
            label: 'Şifre',
            icon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
            enabled: !state.isLoading,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push(AppRoutes.forgotPassword),
              child: const Text('Şifremi unuttum'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Giriş yap',
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          // Daring Duck: sendSignInLinkToEmail ile şifresiz giriş
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.emailLink),
            icon: const Icon(Icons.link),
            label: const Text('E-posta linkiyle şifresiz giriş'),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.go(AppRoutes.register),
            child: const Text('Yeni hesapla kayıt ol'),
          ),
        ],
      ),
    );
  }
}
