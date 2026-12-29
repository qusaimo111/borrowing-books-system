import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';

part 'book_detail_state.dart';

class BookDetailCubit extends Cubit<BookDetailState> {
  BookDetailCubit() : super(BookDetailInitial());

  final Api _api = Api();
  bool isFavorite = false;

  Future<void> toggleFavorite({required int bookId}) async {
    try {
      final response = await _api.post(
        url: '$baseUrl/favorites/$bookId/toggle',
      );
      isFavorite = !isFavorite;
      String msg = isFavorite ? 'added_to_favorites' : 'removed_from_favorites';
      if (response is Map && response['message'] != null) {
        final serverMsg = response['message'].toString().trim();
        if (serverMsg.isNotEmpty) {
          msg = serverMsg;
        }
      }
      emit(BookDetailFavoriteToggled(isFavorite: isFavorite, message: msg));
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      emit(BookDetailFailure(errorText));
    }
  }

  Future<void> createBorrowOrder({
    required int bookId,
    required double price,
    required int quantity,
    required String location,
    required String paymentInfo,
    String? returnDate,
  }) async {
    emit(BookDetailSubmitting());
    try {
      final item = {
        'book_id': bookId,
        'quantity': quantity,
        'price': price,
        if (returnDate != null && returnDate.trim().isNotEmpty)
          'return_date': returnDate.trim(),
      };

      final payload = {
        'location': location.trim(),
        'payment_info': paymentInfo.trim(),
        'total_price': price * quantity,
        'items': [item],
      };

      final response = await _api.post(url: '$baseUrl/orders', body: payload);

      String message = 'order_success';
      if (response is Map && response['message'] != null) {
        final serverMsg = response['message'].toString().trim();
        if (serverMsg.isNotEmpty) {
          message = serverMsg;
        }
      }

      emit(BookDetailOrderSuccess(message));
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      emit(BookDetailFailure(errorText));
    }
  }
}
