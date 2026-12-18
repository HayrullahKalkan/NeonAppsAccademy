import 'package:flutter/widgets.dart';

import '../../../../core/widgets/app_snackbar.dart';
import '../cubit/auth_form_cubit.dart';

/// Form ekranlarının BlocListener'ı: Cubit bir mesaj verdiyse gösterir.
void showAuthFeedback(BuildContext context, AuthFormState state) {
  final message = state.message;
  if (message == null) return;
  showAppSnackBar(
    context,
    message,
    isError: state.status == FormStatus.failure,
  );
}
