part of 'admin_cubit.dart';

sealed class AdminState {}

final class AdminInitial extends AdminState {}

final class AdminLoading extends AdminState {}

final class AdminLoaded extends AdminState {
  final List<dynamic> orders;
  final List<dynamic> books;
  final List<dynamic> categories;
  final String? snackMessage;
  final bool isError;

  AdminLoaded({
    required this.orders,
    required this.books,
    required this.categories,
    this.snackMessage,
    this.isError = false,
  });
}

final class AdminFailure extends AdminState {
  final String errMessage;

  AdminFailure(this.errMessage);
}
