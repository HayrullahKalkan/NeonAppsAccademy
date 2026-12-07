import 'package:equatable/equatable.dart';
import 'package:gotham_intelligence/features/citizen/domain/entities/citizen.dart';

sealed class CitizenState extends Equatable {
  const CitizenState();

  @override
  List<Object?> get props => [];
}

final class CitizenInitial extends CitizenState {
  const CitizenInitial();
}
final class CitizenLoading extends CitizenState {
  const CitizenLoading();
}

final class CitizenSuccess extends CitizenState {
  final Citizen citizen;

  const CitizenSuccess(this.citizen);

  @override
  List<Object?> get props => [citizen];
}

final class CitizenError extends CitizenState {
  final String message;

  const CitizenError(this.message);

  @override
  List<Object?> get props => [message];
}
