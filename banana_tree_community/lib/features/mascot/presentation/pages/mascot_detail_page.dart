import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: mascot.imageUrl));
    messenger.showSnackBar(
      const SnackBar(content: Text('Bağlantı panoya kopyalandı')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<MascotDetailCubit, MascotDetailState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message!),
            backgroundColor: state.status == SaveStatus.failure
                ? theme.colorScheme.error
                : null,
          ),
        );
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Maskotumuz 🏆')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CachedNetworkImage(
                    imageUrl: mascot.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Download URL', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  mascot.imageUrl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _copyUrl(context),
                  icon: const Icon(Icons.copy),
                  label: const Text('Kopyala'),
                ),
              ),
              const SizedBox(height: 16),

              // Görev maddesi 6: "Download Mascot Photo" butonu
              FilledButton.icon(
                onPressed: state.isSaving
                    ? null
                    : context.read<MascotDetailCubit>().saveToGallery,
                icon: state.isSaving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download),
                label: const Text('Download Mascot Photo'),
              ),
            ],
          ),
        );
      },
    );
  }
}
