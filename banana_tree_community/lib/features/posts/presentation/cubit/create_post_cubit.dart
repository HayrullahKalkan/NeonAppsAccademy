import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/create_post.dart';

part 'create_post_state.dart';

class CreatePostCubit extends Cubit<CreatePostState> {
  CreatePostCubit({required this._createPost, required this._author})
    : super(const CreatePostState());

  factory CreatePostCubit.of(PostRepository repository, AppUser author) =>
      CreatePostCubit(createPost: CreatePost(repository), author: author);

  final CreatePost _createPost;
  final AppUser _author;

  void imageSelected(String path) {
    emit(state.copyWith(imagePath: path, status: CreatePostStatus.editing));
  }

  void imageRemoved() {
    if (state.isUploading) return;
    emit(const CreatePostState());
  }

  Future<void> submit(String description) async {
    if (state.isUploading) return;
    emit(state.copyWith(status: CreatePostStatus.uploading, progress: 0));

    try {
      await _createPost(
        author: _author,
        imagePath: state.imagePath,
        description: description,
        onProgress: (p) {
          if (!isClosed) emit(state.copyWith(progress: p));
        },
      );
      if (isClosed) return;
      emit(state.copyWith(status: CreatePostStatus.success));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(status: CreatePostStatus.failure, message: e.message),
      );
    }
  }
}
