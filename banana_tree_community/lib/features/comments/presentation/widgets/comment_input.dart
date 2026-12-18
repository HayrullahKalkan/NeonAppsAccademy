import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/usecases/add_comment.dart';
import '../cubit/comments_cubit.dart';

/// Ekranın altına sabitlenen yorum yazma alanı. Klavye açılınca Scaffold
/// gövdeyi küçülttüğü için alan klavyenin üstünde kalır.
class CommentInput extends StatefulWidget {
  const CommentInput({super.key});

  @override
  State<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() => context.read<CommentsCubit>().send(_controller.text);

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);

    return BlocConsumer<CommentsCubit, CommentsState>(
      listenWhen: (previous, current) =>
          previous.sentCount != current.sentCount || current.message != null,
      listener: (context, state) {
        if (state.message != null) {
          showAppSnackBar(context, state.message!, isError: true);
        } else {
          _controller.clear(); // gönderim başarılı
        }
      },
      buildWhen: (previous, current) =>
          previous.isSending != current.isSending,
      builder: (context, state) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  UserAvatar(
                    name: user?.username ?? '',
                    photoUrl: user?.profileImageUrl,
                    size: 32,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !state.isSending,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: AddComment.maxLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Yorum ekle…',
                        counterText: '',
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                  ),
                  state.isSending
                      ? const Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : TextButton(onPressed: _send, child: const Text('Paylaş')),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
