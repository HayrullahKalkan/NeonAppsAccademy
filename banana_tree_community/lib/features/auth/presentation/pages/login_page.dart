import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthFormCubit.of(context.read<AuthRepository>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthFormCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: showAuthFeedback,
      builder: (context, state) => AuthScaffold(
        title: 'Tekrar hoş geldin',
        subtitle: 'Banana Tree Community\'ye giriş yap',
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'E-posta',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 16),
          PasswordField(controller: _password, onSubmitted: (_) => _submit()),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push(AppRoutes.forgotPassword),
              child: const Text('Şifremi unuttum'),
            ),
          ),
          const SizedBox(height: 8),
          LoadingButton(
            label: 'Giriş yap',
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: 16),
          // Daring Duck: sendSignInLinkToEmail ile şifresiz giriş
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.emailLink),
            icon: const Icon(Icons.link),
            label: const Text('E-posta linkiyle şifresiz giriş'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go(AppRoutes.register),
            child: const Text('Yeni hesapla kayıt ol'),
          ),
        ],
      ),
    );
  }
}
