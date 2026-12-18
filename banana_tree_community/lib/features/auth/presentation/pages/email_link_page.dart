import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/auth_form_cubit.dart';
import '../widgets/auth_widgets.dart';

/// Daring Duck: sendSignInLinkToEmail ile şifresiz giriş (karar 2A).
///
/// 1. Kullanıcı e-postasını yazar, Firebase bir giriş linki gönderir.
/// 2. Kullanıcı linki kopyalayıp buraya yapıştırır, giriş tamamlanır.
/// Linke tıklayınca uygulamanın kendiliğinden açılması (App Links) bu
/// sürümün kapsamında değil; bu yüzden linki elle yapıştırıyoruz.
class EmailLinkPage extends StatelessWidget {
  const EmailLinkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthFormCubit.of(context.read<AuthRepository>()),
      child: const _EmailLinkView(),
    );
  }
}

class _EmailLinkView extends StatefulWidget {
  const _EmailLinkView();

  @override
  State<_EmailLinkView> createState() => _EmailLinkViewState();
}

class _EmailLinkViewState extends State<_EmailLinkView> {
  final _email = TextEditingController();
  final _link = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pasteLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    _link.text = data?.text ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AuthFormCubit, AuthFormState>(
      listener: showAuthFeedback,
      builder: (context, state) {
        final form = context.read<AuthFormCubit>();
        return AuthScaffold(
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
            const AuthGap(),
            PrimaryButton(
              label: '1. Giriş linki gönder',
              isLoading: state.isLoading,
              onPressed: () {
                FocusScope.of(context).unfocus();
                form.sendSignInLink(_email.text);
              },
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'E-postadaki linke DOKUNMA: uzun bas, "Bağlantıyı kopyala" de '
              've buraya yapıştır.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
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
            const AuthGap(),
            OutlinedButton(
              onPressed: state.isLoading
                  ? null
                  : () {
                      FocusScope.of(context).unfocus();
                      form.signInWithEmailLink(
                        email: _email.text,
                        link: _link.text,
                      );
                    },
              child: const Text('2. Linkle giriş yap'),
            ),
          ],
        );
      },
    );
  }
}
