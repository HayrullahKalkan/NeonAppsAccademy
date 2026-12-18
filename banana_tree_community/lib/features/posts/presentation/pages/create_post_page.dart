import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/create_post.dart';
import '../cubit/create_post_cubit.dart';

/// Alt menüdeki "Oluştur" düğmesi bu sayfayı tam ekran açar.
class CreatePostPage extends StatelessWidget {
  const CreatePostPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Router bu sayfaya sadece giriş yapmış kullanıcıyı alır, user null olamaz.
    final author = context.read<AuthCubit>().state.user!;
    return BlocProvider(
      create: (context) =>
          CreatePostCubit.of(context.read<PostRepository>(), author),
      child: const _CreatePostView(),
    );
  }
}

class _CreatePostView extends StatefulWidget {
  const _CreatePostView();

  @override
  State<_CreatePostView> createState() => _CreatePostViewState();
}

class _CreatePostViewState extends State<_CreatePostView> {
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1440,
      imageQuality: 80,
    );
    // Kullanıcı vazgeçtiyse ya da bu sırada ekran kapandıysa hiçbir şey yapma.
    if (picked == null || !mounted) return;
    context.read<CreatePostCubit>().imageSelected(picked.path);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<CreatePostCubit>().submit(_description.text);
  }

  void _onStateChanged(BuildContext context, CreatePostState state) {
    switch (state.status) {
      case CreatePostStatus.success:
        showAppSnackBar(context, 'Gönderin paylaşıldı');
        context.pop();
      case CreatePostStatus.failure:
        showAppSnackBar(
          context,
          state.message ?? 'Bir hata oluştu.',
          isError: true,
        );
      case CreatePostStatus.editing || CreatePostStatus.uploading:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreatePostCubit, CreatePostState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final cubit = context.read<CreatePostCubit>();
        final hasImage = state.imagePath != null;

        return PopScope(
          canPop: !state.isUploading, // yükleme sırasında geri tuşu çalışmaz
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Kapat',
                icon: const Icon(Icons.close),
                onPressed: state.isUploading ? null : () => context.pop(),
              ),
              title: const Text('Yeni gönderi'),
              bottom: state.isUploading
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(3),
                      child: LinearProgressIndicator(value: state.progress),
                    )
                  : null,
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  _ImagePreview(
                    imagePath: state.imagePath,
                    onTap: state.isUploading ? null : _pickImage,
                  ),
                  if (hasImage) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: state.isUploading ? null : _pickImage,
                          icon: const Icon(Icons.swap_horiz),
                          label: const Text('Değiştir'),
                        ),
                        TextButton.icon(
                          onPressed: state.isUploading
                              ? null
                              : cubit.imageRemoved,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Kaldır'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _description,
                    enabled: !state.isUploading,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: CreatePost.maxDescriptionLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Bir açıklama yaz…',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: state.isUploading
                        ? 'Yükleniyor %${(state.progress * 100).round()}'
                        : 'Paylaş',
                    isLoading: state.isUploading,
                    // Fotoğraf seçilmeden buton pasif: doğrulama yine de
                    // CreatePost usecase'inde (asıl kural orada).
                    onPressed: hasImage ? _submit : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.imagePath, required this.onTap});

  final String? imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: path == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Galeriden fotoğraf seç',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                )
              : Image.file(File(path), fit: BoxFit.cover),
        ),
      ),
    );
  }
}
