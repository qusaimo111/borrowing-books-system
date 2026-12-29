part of 'home_cubit.dart';

sealed class HomeState {}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

final class HomeLoaded extends HomeState {
  final List<dynamic> categories;
  final List<dynamic> books;
  final int? selectedCategoryId;

  HomeLoaded({
    required this.categories,
    required this.books,
    this.selectedCategoryId,
  });
}

final class HomeFailure extends HomeState {
  final String errMessage;

  HomeFailure(this.errMessage);
}
