part of 'auth_form_cubit.dart';

enum FormStatus { idle, loading, success, failure }

class AuthFormState extends Equatable {
  const AuthFormState({this.status = FormStatus.idle, this.message});

  final FormStatus status;
  final String? message;

  bool get isLoading => status == FormStatus.loading;

  @override
  List<Object?> get props => [status, message];
}