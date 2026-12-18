import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/gallery/pick_gallery_image.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/selected_image_preview.dart';
import '../../../../core/widgets/upload_progress_bar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/create_post.dart';
import '../cubit/create_post_cubit.dart';

/// Alt menüdeki "Oluştur" düğmesi bu sayfayı tam ekran açar.
///
/// Form sayfası kalıbı: açıklama controller'ı ve sayfanın Cubit'i aynı
/// State'te yaşar ve birlikte kapatılır.
class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  // Router bu sayfaya sadece giriş yapmış kullanıcıyı alır, user null olamaz.
  late final CreatePostCubit _cubit = CreatePostCubit.of(
    context.read<PostRepository>(),
    context.read<AuthCubit>().state.user!,
  );
  final _description = TextEditingController();

  @override
  void dispose() {
    _cubit.close();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final path = await pickGalleryImage();
    // Kullanıcı vazgeçtiyse ya da bu sırada ekran kapandıysa hiçbir şey yapma.
    if (path == null || !mounted) return;
    _cubit.imageSelected(path);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _cubit.submit(_description.text);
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
      bloc: _cubit,
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final isUploading = state.isUploading;
        final hasImage = state.imagePath != null;

        return PopScope(
          canPop: !isUploading, // yükleme sırasında geri tuşu çalışmaz
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Kapat',
                icon: const Icon(Icons.close),
                onPressed: isUploading ? null : () => context.pop(),
              ),
              title: const Text('Yeni gönderi'),
              bottom: isUploading
                  ? UploadProgressBar(progress: state.progress)
                  : null,
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  SelectedImagePreview(
                    imagePath: state.imagePath,
                    onTap: isUploading ? null : _pickImage,
                  ),
                  if (hasImage) ...[
                    const SizedBox(height: AppSpacing.sm),
                    // Dar ekranda ve büyük yazıda alt satıra geçebilsin.
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        TextButton.icon(
                          onPressed: isUploading ? null : _pickImage,
                          icon: const Icon(Icons.swap_horiz),
                          label: const Text('Değiştir'),
                        ),
                        TextButton.icon(
                          onPressed: isUploading ? null : _cubit.imageRemoved,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Kaldır'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _description,
                    enabled: !isUploading,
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
                    label: 'Paylaş',
                    isLoading: isUploading,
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
