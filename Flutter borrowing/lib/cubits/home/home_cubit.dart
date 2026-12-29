import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final Api _api = Api();

  List<dynamic> _categories = [];
  List<dynamic> _books = [];
  int? _selectedCategoryId;

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) {
      return raw.where((e) => e is Map).toList();
    }
    if (raw is Map) {
      final inner = raw['data'] ?? raw['categories'] ?? raw['books'];
      if (inner is List) {
        return inner.where((e) => e is Map).toList();
      }
    }
    return [];
  }

  Future<void> fetchBooks({String? search, int? categoryId}) async {
    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (categoryId != null) {
      queryParams['category_id'] = categoryId.toString();
    }

    final queryString = queryParams.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final url = queryString.isEmpty
        ? '$baseUrl/books'
        : '$baseUrl/books?$queryString';
    final data = await _api.get(url: url);
    // حدّث قائمة الكتب في state من data
  }

  Future<void> loadHomeData({int? categoryId}) async {
    emit(HomeLoading());
    _selectedCategoryId = categoryId;
    try {
      final categoriesResponse = await _api.get(url: '$baseUrl/categories');
      _categories = _extractList(categoriesResponse);

      final booksUrl = categoryId == null
          ? '$baseUrl/books'
          : '$baseUrl/categories/$categoryId/books';
      final booksResponse = await _api.get(url: booksUrl);
      _books = _extractList(booksResponse);

      emit(
        HomeLoaded(
          categories: _categories,
          books: _books,
          selectedCategoryId: _selectedCategoryId,
        ),
      );
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      emit(HomeFailure(errorText));
    }
  }
}
