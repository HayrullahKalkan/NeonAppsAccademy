import '../../domain/entities/coral_fragment.dart';
import '../../domain/entities/discovery_date_range.dart';

enum CoralStatus { initial, loading, success, failure }

class CoralState {
  final CoralStatus status;
  final List<CoralFragment> fragments;

  final String keyword;
  final String? category;
  final DiscoveryDateRange? dateRange;

  final int totalCount;

  final bool hasMore;
  final bool isLoadingMore;
  final bool isMutating;

  final String? errorMessage;
  final String? actionError;

  const CoralState() : this._();

  const CoralState._({
    this.status = CoralStatus.initial,
    this.fragments = const [],
    this.keyword = '',
    this.category,
    this.dateRange,
    this.totalCount = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isMutating = false,
    this.errorMessage,
    this.actionError,
  });

  CoralState copyWith({
    CoralStatus? status,
    List<CoralFragment>? fragments,
    String? keyword,
    String? category,
    DiscoveryDateRange? dateRange,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isMutating,
    String? errorMessage,
    String? actionError,
    bool clearCategory = false,
    bool clearDate = false,
    bool clearError = false,
    bool clearActionError = false,
  }) {
    return CoralState._(
      status: status ?? this.status,
      fragments: fragments == null
          ? this.fragments
          : List.unmodifiable(fragments),
      keyword: keyword ?? this.keyword,
      category: clearCategory ? null : category ?? this.category,
      dateRange: clearDate ? null : dateRange ?? this.dateRange,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      actionError: clearActionError ? null : actionError ?? this.actionError,
    );
  }
}
