part of 'favorites_cubit.dart';

sealed class FavoritesState {}

final class FavoritesInitial extends FavoritesState {}

final class FavoritesLoading extends FavoritesState {}

final class FavoritesLoaded extends FavoritesState {
  final List<dynamic> favorites;

  FavoritesLoaded(this.favorites);
}

final class FavoritesFailure extends FavoritesState {
  final String errMessage;

  FavoritesFailure(this.errMessage);
}
