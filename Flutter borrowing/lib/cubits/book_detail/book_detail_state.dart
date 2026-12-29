part of 'book_detail_cubit.dart';

sealed class BookDetailState {}

final class BookDetailInitial extends BookDetailState {}

final class BookDetailSubmitting extends BookDetailState {}

final class BookDetailOrderSuccess extends BookDetailState {
  final String message;

  BookDetailOrderSuccess(this.message);
}

final class BookDetailFavoriteToggled extends BookDetailState {
  final bool isFavorite;
  final String message;

  BookDetailFavoriteToggled({required this.isFavorite, required this.message});
}

final class BookDetailFailure extends BookDetailState {
  final String errMessage;

  BookDetailFailure(this.errMessage);
}
