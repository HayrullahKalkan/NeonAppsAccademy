import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../profile/domain/usecases/search_users.dart';

enum UserSearchStatus { idle, loading, success, failure }

class UserSearchState extends Equatable {
  const UserSearchState({
    this.query = '',
    this.status = UserSearchStatus.idle,
    this.results = const [],
    this.message,
  });

  final String query;
  final UserSearchStatus status;
  final List<UserProfile> results;
  final String? message;

  bool get isSearching => query.trim().isNotEmpty;

  @override
  List<Object?> get props => [query, status, results, message];
}

/// Keşfet'teki kullanıcı araması. Firestore'da tam metin arama olmadığı için
/// sadece kullanıcı adının BAŞINA göre arıyoruz (ekranda da böyle yazıyor).
class UserSearchCubit extends Cubit<UserSearchState> {
  UserSearchCubit({required this._searchUsers})
    : super(const UserSearchState());

  factory UserSearchCubit.of(ProfileRepository repository) =>
      UserSearchCubit(searchUsers: SearchUsers(repository));

  final SearchUsers _searchUsers;
  Timer? _debounce;

  /// Her harfte değil, yazmaya ara verilince arar (gereksiz okuma olmasın).
  static const _debounceDuration = Duration(milliseconds: 350);

  void queryChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      emit(const UserSearchState());
      return;
    }
    emit(UserSearchState(query: query, status: UserSearchStatus.loading));
    _debounce = Timer(_debounceDuration, () => _search(query));
  }

  Future<void> _search(String query) async {
    try {
      final results = await _searchUsers(query);
      // Bu arada kullanıcı başka bir şey yazdıysa eski sonucu gösterme.
      if (isClosed || state.query != query) return;
      emit(
        UserSearchState(
          query: query,
          status: UserSearchStatus.success,
          results: results,
        ),
      );
    } on Failure catch (e) {
      if (isClosed || state.query != query) return;
      emit(
        UserSearchState(
          query: query,
          status: UserSearchStatus.failure,
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
