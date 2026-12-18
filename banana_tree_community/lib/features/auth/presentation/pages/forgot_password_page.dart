import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_scaffold.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final AuthFormCubit _form = AuthFormCubit.of(
    context.read<AuthRepository>(),
  );
  final _email = TextEditingController();

  @override
  void dispose() {
    _form.close();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _form.resetPassword(_email.text);
  }

  void _onStateChanged(BuildContext context, AuthFormState state) {
    showAuthFeedback(context, state);
    if (state.status == FormStatus.success) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthFormCubit, AuthFormState>(
      bloc: _form,
      listener: _onStateChanged,
      builder: (context, state) => AuthScaffold(
        showBackButton: true,
        title: 'Şifreni mi unuttun?',
        subtitle: 'E-posta adresini yaz, sana sıfırlama bağlantısı gönderelim.',
        children: [
          AppTextField(
            controller: _email,
            label: 'E-posta',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _submit(),
            enabled: !state.isLoading,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Bağlantı gönder',
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
