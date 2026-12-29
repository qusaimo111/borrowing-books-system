import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';

part 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(FavoritesInitial());

  final Api _api = Api();

  Future<void> loadFavorites() async {
    if (isClosed) return;
    if (state is! FavoritesLoaded) emit(FavoritesLoading());
    try {
      final response = await _api.get(url: '$baseUrl/favorites');
      List<dynamic> items = [];

      if (response is List) {
        items = List<dynamic>.from(response);
      } else if (response is Map) {
        if (response['data'] is List) {
          items = List<dynamic>.from(response['data'] as List<dynamic>);
        } else if (response['favorites'] is List) {
          items = List<dynamic>.from(response['favorites'] as List<dynamic>);
        }
      }

      if (!isClosed) emit(FavoritesLoaded(items));
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      if (!isClosed) emit(FavoritesFailure(errorText));
    }
  }

  Future<void> removeFavorite(int bookId) async {
    try {
      await _api.post(url: '$baseUrl/favorites/$bookId/toggle');
      await loadFavorites();
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      if (!isClosed) emit(FavoritesFailure(errorText));
    }
  }
}
