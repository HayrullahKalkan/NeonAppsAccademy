import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/time_ago.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';
import '../../domain/usecases/add_comment.dart';
import '../cubit/comments_cubit.dart';

class CommentsPage extends StatelessWidget {
  const CommentsPage({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final author = context.read<AuthCubit>().state.user!;
    return BlocProvider(
      create: (context) => CommentsCubit.of(
        context.read<CommentRepository>(),
        postId: postId,
        author: author,
      ),
      child: const _CommentsView(),
    );
  }
}

class _CommentsView extends StatefulWidget {
  const _CommentsView();

  @override
  State<_CommentsView> createState() => _CommentsViewState();
}

class _CommentsViewState extends State<_CommentsView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() => context.read<CommentsCubit>().send(_controller.text);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CommentsCubit, CommentsState>(
      listenWhen: (previous, current) =>
          previous.sentCount != current.sentCount || current.message != null,
      listener: (context, state) {
        if (state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message!),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        } else {
          _controller.clear(); // gönderim başarılı
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Yorumlar')),
          body: Column(
            children: [
              Expanded(child: _CommentList(state: state)),
              const Divider(height: 1),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          enabled: !state.isSending,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: AddComment.maxLength,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            hintText: 'Destek ol, bir yorum yaz 🌱',
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: state.isSending ? null : _send,
                        icon: state.isSending
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommentList extends StatelessWidget {
  const _CommentList({required this.state});

  final CommentsState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case CommentsStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case CommentsStatus.failure when state.comments.isEmpty:
        return Center(
          child: FilledButton(
            onPressed: context.read<CommentsCubit>().retry,
            child: const Text('Tekrar dene'),
          ),
        );
      case _ when state.comments.isEmpty:
        return const Center(
          child: Text(
            'Henüz yorum yok.\nİlk desteği sen ver! 🌱',
            textAlign: TextAlign.center,
          ),
        );
      case _:
        final comments = state.comments;
        return ListView.builder(
          reverse: true, // en alttan başla (sohbet gibi)
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: comments.length,
          itemBuilder: (context, index) {
            // reverse: true listeyi ters çizer; en yeni yorum en altta kalsın diye
            // indeksi de sondan alıyoruz.
            final comment = comments[comments.length - 1 - index];
            return _CommentTile(key: ValueKey(comment.id), comment: comment);
          },
        );
    }
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({super.key, required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = comment.authorUsername.isEmpty
        ? '?'
        : comment.authorUsername[0].toUpperCase();

    return ListTile(
      leading: CircleAvatar(child: Text(initial)),
      title: Row(
        children: [
          Text(
            comment.authorUsername,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Text(
            timeAgo(comment.createdAt),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      subtitle: Text(comment.text),
    );
  }
}
