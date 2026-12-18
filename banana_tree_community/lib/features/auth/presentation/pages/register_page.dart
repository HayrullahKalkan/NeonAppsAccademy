import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/auth_policy.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthFormCubit.of(context.read<AuthRepository>()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirmation = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _passwordConfirmation.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthFormCubit>().register(
      username: _username.text,
      email: _email.text,
      password: _password.text,
      passwordConfirmation: _passwordConfirmation.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: showAuthFeedback,
      builder: (context, state) => AuthScaffold(
        title: 'Topluluğa katıl',
        subtitle: 'Filizinin büyüme yolculuğunu paylaşmaya başla',
        children: [
          TextField(
            controller: _username,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Kullanıcı adı',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'E-posta',
              prefixIcon: Icon(Icons.mail_outline),
              helperText:
                  '@${AuthPolicy.teamEmailDomain} adresleri takım üyesi olur',
            ),
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          // Daring Duck: "password and verification password must be equal"
          PasswordField(
            controller: _passwordConfirmation,
            label: 'Şifre (tekrar)',
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          LoadingButton(
            label: 'Kayıt ol',
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Daha önce kayıt oldun mu? Giriş yap'),
          ),
        ],
      ),
    );
  }
}
