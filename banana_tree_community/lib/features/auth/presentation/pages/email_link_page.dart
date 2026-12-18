import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_scaffold.dart';

/// Daring Duck: sendSignInLinkToEmail ile şifresiz giriş (karar 2A).
///
/// 1. Kullanıcı e-postasını yazar, Firebase bir giriş linki gönderir.
/// 2. Kullanıcı linki kopyalayıp buraya yapıştırır, giriş tamamlanır.
/// Linke tıklayınca uygulamanın kendiliğinden açılması (App Links) bu
/// sürümün kapsamında değil; bu yüzden linki elle yapıştırıyoruz.
class EmailLinkPage extends StatefulWidget {
  const EmailLinkPage({super.key});

  @override
  State<EmailLinkPage> createState() => _EmailLinkPageState();
}

class _EmailLinkPageState extends State<EmailLinkPage> {
  late final AuthFormCubit _form = AuthFormCubit.of(
    context.read<AuthRepository>(),
  );
  final _email = TextEditingController();
  final _link = TextEditingController();

  @override
  void dispose() {
    _form.close();
    _email.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pasteLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    _link.text = data?.text ?? '';
  }

  void _sendLink() {
    FocusScope.of(context).unfocus();
    _form.sendSignInLink(_email.text);
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    _form.signInWithEmailLink(email: _email.text, link: _link.text);
  }

  @override
  Widget build(BuildContext context) {
    final hintStyle = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return BlocConsumer<AuthFormCubit, AuthFormState>(
      bloc: _form,
      listener: showAuthFeedback,
      builder: (context, state) => AuthScaffold(
        showBackButton: true,
        title: 'Şifresiz giriş',
        subtitle: 'E-postana tek kullanımlık bir giriş linki gönderelim.',
        children: [
          AppTextField(
            controller: _email,
            label: 'E-posta',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            enabled: !state.isLoading,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: '1. Giriş linki gönder',
            isLoading: state.isLoading,
            onPressed: _sendLink,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'E-postadaki linke DOKUNMA: uzun bas, "Bağlantıyı kopyala" de '
            've buraya yapıştır.',
            style: hintStyle,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _link,
            label: 'Giriş linki',
            icon: Icons.link,
            keyboardType: TextInputType.url,
            enabled: !state.isLoading,
            suffix: IconButton(
              tooltip: 'Panodan yapıştır',
              icon: const Icon(Icons.content_paste),
              onPressed: _pasteLink,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: state.isLoading ? null : _signIn,
            child: const Text('2. Linkle giriş yap'),
          ),
        ],
      ),
    );
  }
}
