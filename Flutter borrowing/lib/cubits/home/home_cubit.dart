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

  int _request = 0;

  Future<void> loadHomeData({int? categoryId, String search = '', bool refreshCategories = false}) async {
    if (isClosed) return;
    final request = ++_request;
    _selectedCategoryId = categoryId;
    if (state is HomeLoaded) {
      emit(HomeLoaded(categories: _categories, books: _books, selectedCategoryId: categoryId, isRefreshing: true));
    } else {
      emit(HomeLoading());
    }
    try {
      final q = search.trim();
      var url = '$baseUrl/books';
      if (q.isNotEmpty) {
        url += '?search=${Uri.encodeQueryComponent(q)}${categoryId == null ? '' : '&category_id=$categoryId'}';
      } else if (categoryId != null) {
        url = '$baseUrl/categories/$categoryId/books';
      }
      // التصنيفات تُحمّل مرة واحدة، ومع الكتب بنفس الوقت
      final results = await Future.wait([
        _api.get(url: url),
        if (refreshCategories || _categories.isEmpty) _api.get(url: '$baseUrl/categories'),
      ]);
      if (isClosed || request != _request) return;
      _books = _extractList(results[0]);
      if (results.length > 1) _categories = _extractList(results[1]);
      emit(HomeLoaded(categories: _categories, books: _books, selectedCategoryId: _selectedCategoryId));
    } catch (e) {
      if (!isClosed && request == _request) emit(HomeFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
