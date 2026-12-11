import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coral_fragment.dart';
import '../../domain/repositories/coral_repository.dart';
import 'coral_state.dart';

class CoralCubit extends Cubit<CoralState> {
  final CoralRepository _repository;

  static const int _pageSize = 30;

  Timer? _debounce;
  int _requestId = 0;

  CoralCubit(this._repository) : super(const CoralState());

  // READ

  Future<void> loadFragments() async {
    if (isClosed) return;

    final requestId = _prepareReload(state);

    await _fetchFirstPage(requestId);
  }

  int _prepareReload(CoralState nextState) {
    _debounce?.cancel();

    final requestId = ++_requestId;

    emit(
      nextState.copyWith(
        status: CoralStatus.loading,
        fragments: const [],
        hasMore: false,
        isLoadingMore: false,
        clearError: true,
      ),
    );

    return requestId;
  }

  Future<void> _fetchFirstPage(int requestId) async {
    if (!_isCurrentRequest(requestId)) return;

    final currentState = state;

    try {
      final fragments = await _repository.getFragments(
        keyword: currentState.keyword,
        category: currentState.category,
        date: currentState.selectedDate,
        offset: 0,
        limit: _pageSize,
      );

      if (!_isCurrentRequest(requestId)) return;

      final totalCount = await _repository.countFragments();

      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          status: CoralStatus.success,
          fragments: List.unmodifiable(fragments),
          totalCount: totalCount,
          hasMore: fragments.length == _pageSize,
          clearError: true,
        ),
      );
    } catch (error) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          status: CoralStatus.failure,
          errorMessage: 'Failed to load fragments.',
        ),
      );
    }
  }

  // PAGINATION

  Future<void> loadMore() async {
    if (isClosed ||
        state.status != CoralStatus.success ||
        state.isLoadingMore ||
        state.isMutating ||
        !state.hasMore) {
      return;
    }

    final requestId = _requestId;
    final currentState = state;

    emit(state.copyWith(isLoadingMore: true, clearError: true));

    try {
      final fragments = await _repository.getFragments(
        keyword: currentState.keyword,
        category: currentState.category,
        date: currentState.selectedDate,
        offset: currentState.fragments.length,
        limit: _pageSize,
      );

      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          fragments: List.unmodifiable([...state.fragments, ...fragments]),
          hasMore: fragments.length == _pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      if (!_isCurrentRequest(requestId)) return;

      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: 'Failed to load more fragments.',
        ),
      );
    }
  }

  // SEARCH

  void searchFragments(String keyword) {
    if (isClosed || keyword == state.keyword) return;

    final requestId = _prepareReload(state.copyWith(keyword: keyword));

    _debounce = Timer(const Duration(milliseconds: 350), () {
      unawaited(_fetchFirstPage(requestId));
    });
  }

  // FILTER

  Future<void> filterByCategory(String? category) async {
    if (isClosed) return;

    final requestId = _prepareReload(
      state.copyWith(category: category, clearCategory: category == null),
    );

    await _fetchFirstPage(requestId);
  }

  Future<void> filterByDate(DateTime? date) async {
    if (isClosed) return;

    final requestId = _prepareReload(
      state.copyWith(selectedDate: date, clearDate: date == null),
    );

    await _fetchFirstPage(requestId);
  }

  Future<void> clearFilters() async {
    if (isClosed) return;

    final requestId = _prepareReload(
      state.copyWith(keyword: '', clearCategory: true, clearDate: true),
    );

    await _fetchFirstPage(requestId);
  }

  // CREATE

  Future<bool> addFragment(CoralFragment fragment) {
    return _mutate(() async {
      await _repository.addFragment(fragment);
    });
  }

  // UPDATE

  Future<bool> updateFragment(CoralFragment fragment) {
    return _mutate(() async {
      await _repository.updateFragment(fragment);
    });
  }

  // DELETE

  Future<bool> deleteFragment(int id) {
    return _mutate(() async {
      final deleted = await _repository.deleteFragment(id);

      if (!deleted) {
        throw StateError('Fragment not found.');
      }
    });
  }

  // COMMON MUTATION LOGIC

  Future<bool> _mutate(Future<void> Function() operation) async {
    if (isClosed || state.isMutating) return false;

    emit(state.copyWith(isMutating: true, clearActionError: true));

    try {
      await operation();

      if (!isClosed) {
        await loadFragments();
      }

      return true;
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(actionError: 'Failed to complete operation.'));
      }

      return false;
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isMutating: false));
      }
    }
  }

  bool _isCurrentRequest(int requestId) {
    return !isClosed && requestId == _requestId;
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _requestId++;

    return super.close();
  }
}
