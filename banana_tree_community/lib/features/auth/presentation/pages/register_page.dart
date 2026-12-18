import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/auth_policy.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

/// Daring Duck: "account creation" ekranı. Uygulamanın ilk ekranı ve
/// çıkış yapıldığında dönülen ekran (router'daki yönlendirme).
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
        title: 'Hesap oluştur',
        subtitle: 'Filizinin büyüme yolculuğunu toplulukla paylaş.',
        children: [
          AppTextField(
            controller: _username,
            label: 'Kullanıcı adı',
            icon: Icons.alternate_email,
            helperText: 'Küçük harf, rakam ve _ (3-20 karakter)',
            textInputAction: TextInputAction.next,
            enabled: !state.isLoading,
          ),
          const AuthGap(),
          AppTextField(
            controller: _email,
            label: 'E-posta',
            icon: Icons.mail_outline,
            helperText:
                '@${AuthPolicy.teamEmailDomain} adresleri takım üyesi olur',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            enabled: !state.isLoading,
          ),
          const AuthGap(),
          AppTextField(
            controller: _password,
            label: 'Şifre',
            icon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            enabled: !state.isLoading,
          ),
          const AuthGap(),
          // Daring Duck: "password and verification password must be equal"
          AppTextField(
            controller: _passwordConfirmation,
            label: 'Şifre (tekrar)',
            icon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            enabled: !state.isLoading,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Kayıt ol',
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Daha önce kayıt oldun mu? Giriş yap'),
          ),
        ],
      ),
    );
  }
}
