import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../comments/domain/repositories/comment_repository.dart';
import '../../../comments/presentation/cubit/comments_cubit.dart';
import '../../domain/repositories/post_repository.dart';
import '../cubit/post_detail_cubit.dart';
import '../widgets/post_detail_body.dart';

/// Gönderi + yorumlar tek sayfada. Akıştaki yorum ikonu, Keşfet/Profil
/// ızgarası ve FCM bildirimi (postId) bu sayfayı açar.
///
/// Bağımlılık yönü: posts → comments. Comments özelliği gönderiyi tanımaz,
/// sadece postId ile çalışır.
class PostDetailPage extends StatelessWidget {
  const PostDetailPage({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final author = context.read<AuthCubit>().state.user!;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              PostDetailCubit.of(context.read<PostRepository>(), postId),
        ),
        BlocProvider(
          create: (context) => CommentsCubit.of(
            context.read<CommentRepository>(),
            postId: postId,
            author: author,
          ),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Gönderi')),
        body: const PostDetailBody(),
      ),
    );
  }
}
