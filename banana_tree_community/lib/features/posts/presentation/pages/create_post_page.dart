import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/create_post.dart';
import '../cubit/create_post_cubit.dart';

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
    final messenger = ScaffoldMessenger.of(context);
    switch (state.status) {
      case CreatePostStatus.success:
        messenger.showSnackBar(
          const SnackBar(content: Text('Gönderin paylaşıldı 🌱')),
        );
        context.pop();
      case CreatePostStatus.failure:
        messenger.showSnackBar(
          SnackBar(
            content: Text(state.message ?? 'Bir hata oluştu.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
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
        return PopScope(
          canPop: !state.isUploading, // yükleme sırasında geri tuşu çalışmaz
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Yeni gönderi'),
              actions: [
                TextButton(
                  onPressed: state.isUploading ? null : _submit,
                  child: const Text('Paylaş'),
                ),
              ],
              bottom: state.isUploading
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(4),
                      child: LinearProgressIndicator(value: state.progress),
                    )
                  : null,
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ImageBox(
                  imagePath: state.imagePath,
                  onTap: state.isUploading ? null : _pickImage,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _description,
                  enabled: !state.isUploading,
                  maxLines: 4,
                  maxLength: CreatePost.maxDescriptionLength,
                  decoration: const InputDecoration(
                    hintText: 'Bugün filizin nasıl? 🌱',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ImageBox extends StatelessWidget {
  const _ImageBox({required this.imagePath, required this.onTap});

  final String? imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: imagePath == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 56,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 8),
                    const Text('Galeriden fotoğraf seç'),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(File(imagePath!), fit: BoxFit.cover),
                ),
        ),
      ),
    );
  }
}
