import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../cubit/mascot_cubit.dart';

class MascotPage extends StatelessWidget {
  const MascotPage({super.key});

  @override
  Widget build(BuildContext context) {
    final owner = context.read<AuthCubit>().state.user!;
    return BlocProvider(
      create: (context) =>
          MascotCubit.of(context.read<MascotRepository>(), owner),
      child: const _MascotView(),
    );
  }
}

class _MascotView extends StatelessWidget {
  const _MascotView();

  Future<void> _pickImage(BuildContext context) async {
    final cubit = context.read<MascotCubit>();
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1440,
      imageQuality: 85,
    );
    if (picked == null) return; // vazgeçti
    cubit.imageSelected(picked.path);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MascotCubit, MascotState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == MascotStatus.uploaded && state.mascot != null) {
          // Görev maddesi 5: URL'yi başka bir ekranda göster
          context.push(AppRoutes.mascotDetail, extra: state.mascot);
        } else if (state.status == MascotStatus.failure) {
          showAppSnackBar(
            context,
            state.message ?? 'Bir hata oluştu.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        final hasImage = state.imagePath != null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Takım maskotu'),
            bottom: state.isUploading
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(3),
                    child: LinearProgressIndicator(value: state.progress),
                  )
                : null,
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Text(
                'Evcil hayvanının ya da en sevdiğin hayvanın fotoğrafını '
                'takımın maskotu yap.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Görev maddesi 2: fotoğraf seçilince görsel ve yükleme butonu görünür
              if (hasImage) ...[
                ClipRRect(
                  borderRadius: AppRadius.lgAll,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.file(
                      File(state.imagePath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  icon: Icons.cloud_upload_outlined,
                  isLoading: state.isUploading,
                  onPressed: context.read<MascotCubit>().upload,
                  label: 'Maskotu yükle',
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              // Görev maddesi 1: galeriden seç
              OutlinedButton.icon(
                onPressed: state.isUploading ? null : () => _pickImage(context),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  hasImage ? 'Başka fotoğraf seç' : 'Galeriden maskot seç',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
