import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/copyable_text_box.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/mascot.dart';
import '../../domain/repositories/mascot_repository.dart';
import '../cubit/mascot_detail_cubit.dart';

/// Chasing Legends madde 5-7: download URL'yi göster, fotoğrafı Storage'dan
/// indirip galeriye kaydet ("Download Mascot Photo").
class MascotDetailPage extends StatefulWidget {
  const MascotDetailPage({super.key, required this.mascot});

  final Mascot mascot;

  @override
  State<MascotDetailPage> createState() => _MascotDetailPageState();
}

class _MascotDetailPageState extends State<MascotDetailPage> {
  late final MascotDetailCubit _cubit = MascotDetailCubit.of(
    context.read<MascotRepository>(),
    widget.mascot,
  );

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _showResult(BuildContext context, MascotDetailState state) {
    showAppSnackBar(
      context,
      state.message!,
      isError: state.status == SaveStatus.failure,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mascot = widget.mascot;

    return BlocConsumer<MascotDetailCubit, MascotDetailState>(
      bloc: _cubit,
      listenWhen: (previous, current) =>
          previous.status != current.status && current.message != null,
      listener: _showResult,
      builder: (context, state) => Scaffold(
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
            Text(
              'Download URL',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            CopyableTextBox(
              text: mascot.imageUrl,
              copiedMessage: 'Bağlantı panoya kopyalandı',
            ),
            const SizedBox(height: AppSpacing.lg),
            // Görev maddesi 6: "Download Mascot Photo" butonu
            PrimaryButton(
              icon: Icons.download,
              label: 'Download Mascot Photo',
              isLoading: state.isSaving,
              onPressed: _cubit.saveToGallery,
            ),
          ],
        ),
      ),
    );
  }
}
