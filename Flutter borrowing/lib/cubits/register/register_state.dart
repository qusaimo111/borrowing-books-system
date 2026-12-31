part of 'register_cubit.dart';

sealed class RegisterState {}

final class RegisterInitial extends RegisterState {}

final class RegisterLoading extends RegisterState {}

final class RegisterSuccess extends RegisterState {
  final String role;
  final String message;

  RegisterSuccess({required this.role, required this.message});
}

final class RegisterFailure extends RegisterState {
  final String errMessage;

  RegisterFailure(this.errMessage);
}
final class RegisterOtpRequired extends RegisterState {
  final String email;
  final String message;

  RegisterOtpRequired({required this.email, required this.message});
}
