import 'package:equatable/equatable.dart';

import '../../domain/entities/citizen.dart';

enum CitizenStatus { initial, loading, success, failure }

class CitizenState extends Equatable {
  final List<Citizen> citizens;
  final CitizenStatus status;
  final String searchQuery;
  final bool isMutating;
  final String? errorMessage;

  const CitizenState() : this._();

  const CitizenState._({
    this.citizens = const [],
    this.status = CitizenStatus.initial,
    this.searchQuery = '',
    this.isMutating = false,
    this.errorMessage,
  });

  List<Citizen> get filteredCitizens {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return citizens;
    }

    return List.unmodifiable(
      citizens.where((citizen) {
        return citizen.fullName.toLowerCase().contains(query) ||
            citizen.email.toLowerCase().contains(query) ||
            citizen.occupation.toLowerCase().contains(query) ||
            citizen.city.toLowerCase().contains(query);
      }),
    );
  }

  int get totalCitizens => citizens.length;

  CitizenState copyWith({
    List<Citizen>? citizens,
    CitizenStatus? status,
    String? searchQuery,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CitizenState._(
      citizens: citizens == null
          ? this.citizens
          : List<Citizen>.unmodifiable(citizens),
      status: status ?? this.status,
      searchQuery: searchQuery ?? this.searchQuery,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    citizens,
    status,
    searchQuery,
    isMutating,
    errorMessage,
  ];
}
