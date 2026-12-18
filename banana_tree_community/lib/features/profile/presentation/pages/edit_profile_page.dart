import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/profile_limits.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../cubit/edit_profile_cubit.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key, required this.profile});

  /// Profil sayfasından gelir; formun ilk değerleri.
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          EditProfileCubit.of(context.read<ProfileRepository>(), profile.uid),
      child: _EditProfileView(profile: profile),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView({required this.profile});

  final UserProfile profile;

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  late final _username = TextEditingController(text: widget.profile.username);
  late final _displayName = TextEditingController(
    text: widget.profile.displayName ?? '',
  );
  late final _bio = TextEditingController(text: widget.profile.bio ?? '');

  @override
  void dispose() {
    _username.dispose();
    _displayName.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    context.read<EditProfileCubit>().changePhoto(picked.path);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().save(
      currentUsername: widget.profile.username,
      username: _username.text,
      displayName: _displayName.text,
      bio: _bio.text,
    );
  }

  void _onStateChanged(BuildContext context, EditProfileState state) {
    if (state.status == EditProfileStatus.saved) {
      showAppSnackBar(context, 'Profil güncellendi.');
      context.pop();
      return;
    }
    final message = state.message;
    if (message != null) {
      showAppSnackBar(
        context,
        message,
        isError: state.status == EditProfileStatus.failure,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fotoğraf yüklenince oturumdaki kullanıcı yenilenir (repository'deki
    // reload); yeni fotoğraf buradan anında görünür.
    final photoUrl =
        context.select((AuthCubit c) => c.state.user?.profileImageUrl) ??
        widget.profile.photoUrl;

    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listener: _onStateChanged,
      builder: (context, state) {
        return PopScope(
          canPop: !state.isBusy,
          child: Scaffold(
            appBar: AppBar(title: const Text('Profili düzenle')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        UserAvatar(
                          name: _username.text,
                          photoUrl: photoUrl,
                          size: 96,
                        ),
                        if (state.isUploadingPhoto)
                          SizedBox.square(
                            dimension: 104,
                            child: CircularProgressIndicator(
                              value: state.photoProgress,
                              strokeWidth: 3,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: TextButton(
                      onPressed: state.isBusy ? null : _pickPhoto,
                      child: const Text('Fotoğrafı değiştir'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _displayName,
                    label: 'Görünen ad',
                    icon: Icons.badge_outlined,
                    maxLength: ProfileLimits.displayNameMaxLength,
                    textInputAction: TextInputAction.next,
                    enabled: !state.isBusy,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _username,
                    label: 'Kullanıcı adı',
                    icon: Icons.alternate_email,
                    helperText: 'Küçük harf, rakam ve _ (3-20 karakter)',
                    textInputAction: TextInputAction.next,
                    enabled: !state.isBusy,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _bio,
                    label: 'Biyografi',
                    icon: Icons.notes_outlined,
                    maxLength: ProfileLimits.bioMaxLength,
                    maxLines: 4,
                    enabled: !state.isBusy,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: 'Kaydet',
                    isLoading: state.status == EditProfileStatus.saving,
                    onPressed: state.isUploadingPhoto ? null : _save,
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
