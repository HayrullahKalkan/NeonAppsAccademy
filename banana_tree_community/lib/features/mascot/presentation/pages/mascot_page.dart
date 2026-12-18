import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/gallery/pick_gallery_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/selected_image_preview.dart';
import '../../../../core/widgets/upload_progress_bar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../cubit/mascot_cubit.dart';

/// Chasing Legends: maskot seç (madde 1), göster + yükle (madde 2-4),
/// yüklenince URL ekranına geç (madde 5).
class MascotPage extends StatefulWidget {
  const MascotPage({super.key});

  @override
  State<MascotPage> createState() => _MascotPageState();
}

class _MascotPageState extends State<MascotPage> {
  late final MascotCubit _cubit = MascotCubit.of(
    context.read<MascotRepository>(),
    context.read<AuthCubit>().state.user!,
  );

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final path = await pickGalleryImage(imageQuality: 85);
    if (path == null || !mounted) return; // vazgeçti
    _cubit.imageSelected(path);
  }

  void _onStateChanged(BuildContext context, MascotState state) {
    final mascot = state.mascot;
    if (state.status == MascotStatus.uploaded && mascot != null) {
      // Görev maddesi 5: URL'yi başka bir ekranda göster
      context.push(AppRoutes.mascotDetail, extra: mascot);
    } else if (state.status == MascotStatus.failure) {
      showAppSnackBar(
        context,
        state.message ?? 'Bir hata oluştu.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final introStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary);

    return BlocConsumer<MascotCubit, MascotState>(
      bloc: _cubit,
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final hasImage = state.imagePath != null;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Takım maskotu'),
            bottom: state.isUploading
                ? UploadProgressBar(progress: state.progress)
                : null,
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Text(
                'Evcil hayvanının ya da en sevdiğin hayvanın fotoğrafını '
                'takımın maskotu yap.',
                textAlign: TextAlign.center,
                style: introStyle,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Görev maddesi 1-2: galeriden seç, seçilen görseli göster
              SelectedImagePreview(
                imagePath: state.imagePath,
                onTap: state.isUploading ? null : _pickImage,
                placeholderLabel: 'Galeriden maskot seç',
              ),
              const SizedBox(height: AppSpacing.lg),
              if (hasImage) ...[
                PrimaryButton(
                  icon: Icons.cloud_upload_outlined,
                  label: 'Maskotu yükle',
                  isLoading: state.isUploading,
                  onPressed: _cubit.upload,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: state.isUploading ? null : _pickImage,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Başka fotoğraf seç'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
