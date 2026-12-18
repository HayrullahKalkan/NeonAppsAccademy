part of 'comments_cubit.dart';

enum CommentsStatus { loading, success, failure }

class CommentsState extends Equatable {
  const CommentsState({
    this.status = CommentsStatus.loading,
    this.comments = const [],
    this.isSending = false,
    this.sentCount = 0,
    this.message,
  });

  final CommentsStatus status;
  final List<Comment> comments;
  final bool isSending;

  /// Her başarılı gönderimde artar; ekran bunu görünce metin kutusunu temizler.
  final int sentCount;

  final String? message;

  CommentsState copyWith({
    CommentsStatus? status,
    List<Comment>? comments,
    bool? isSending,
    int? sentCount,
    String? message,
  }) {
    return CommentsState(
      status: status ?? this.status,
      comments: comments ?? this.comments,
      isSending: isSending ?? this.isSending,
      sentCount: sentCount ?? this.sentCount,
      message: message, // tek seferlik
    );
  }

  @override
  List<Object?> get props => [status, comments, isSending, sentCount, message];
}
