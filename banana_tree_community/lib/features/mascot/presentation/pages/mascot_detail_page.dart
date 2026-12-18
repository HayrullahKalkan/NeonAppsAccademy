import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/mascot.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../cubit/mascot_detail_cubit.dart';

class MascotDetailPage extends StatelessWidget {
  const MascotDetailPage({super.key, required this.mascot});

  final Mascot mascot;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MascotDetailCubit.of(context.read<MascotRepository>(), mascot),
      child: _MascotDetailView(mascot: mascot),
    );
  }
}

class _MascotDetailView extends StatelessWidget {
  const _MascotDetailView({required this.mascot});

  final Mascot mascot;

  Future<void> _copyUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: mascot.imageUrl));
    if (!context.mounted) return;
    showAppSnackBar(context, 'Bağlantı panoya kopyalandı');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<MascotDetailCubit, MascotDetailState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.message != null,
      listener: (context, state) {
        showAppSnackBar(
          context,
          state.message!,
          isError: state.status == SaveStatus.failure,
        );
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Maskotumuz')),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              ClipRRect(
                borderRadius: AppRadius.lgAll,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: AppNetworkImage(url: mascot.imageUrl),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Download URL', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: AppRadius.mdAll,
                ),
                child: SelectableText(
                  mascot.imageUrl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _copyUrl(context),
                  icon: const Icon(Icons.copy),
                  label: const Text('Kopyala'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Görev maddesi 6: "Download Mascot Photo" butonu
              PrimaryButton(
                icon: Icons.download,
                isLoading: state.isSaving,
                onPressed: context.read<MascotDetailCubit>().saveToGallery,
                label: 'Download Mascot Photo',
              ),
            ],
          ),
        );
      },
    );
  }
}
