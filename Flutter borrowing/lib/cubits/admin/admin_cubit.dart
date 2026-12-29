import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';

part 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  AdminCubit() : super(AdminInitial());

  final Api _api = Api();

  List<dynamic> _orders = [];
  List<dynamic> _books = [];
  List<dynamic> _categories = [];

  List<dynamic> _extractList(dynamic response, List<String> keys) {
    if (response is List) {
      return List<dynamic>.from(response);
    }
    if (response is Map) {
      for (final key in keys) {
        if (response[key] is List) {
          return List<dynamic>.from(response[key] as List<dynamic>);
        }
      }
      if (response['data'] is Map) {
        final dataMap = response['data'] as Map;
        for (final key in keys) {
          if (dataMap[key] is List) {
            return List<dynamic>.from(dataMap[key] as List<dynamic>);
          }
        }
      }
    }
    return <dynamic>[];
  }

  void _emitLoaded({String? snackMessage, bool isError = false}) {
    if (isClosed) return;
    emit(
      AdminLoaded(
        orders: List<dynamic>.from(_orders),
        books: List<dynamic>.from(_books),
        categories: List<dynamic>.from(_categories),
        snackMessage: snackMessage,
        isError: isError,
      ),
    );
  }

  String _cleanError(Object e) {
    return e.toString().replaceFirst('Exception: ', '').trim();
  }

  Future<void> loadAllData({bool showLoading = true}) async {
    if (isClosed) return;
    if (showLoading) {
      emit(AdminLoading());
    }
    try {
      final results = await Future.wait([
        _api.get(url: '$baseUrl/orders'),
        _api.get(url: '$baseUrl/books'),
        _api.get(url: '$baseUrl/categories'),
      ]);

      _orders = _extractList(results[0], ['orders', 'data']);
      _books = _extractList(results[1], ['books', 'data']);
      _categories = _extractList(results[2], ['categories', 'data']);

      _emitLoaded();
    } catch (e) {
      if (isClosed) return;
      emit(AdminFailure(_cleanError(e)));
    }
  }

  Future<void> updateOrderStatus({
    required int orderId,
    String? status,
    String? paymentStatus,
  }) async {
    try {
      String? lastMessage;

      if (status != null && status.trim().isNotEmpty) {
        final resStatus = await _api.post(
          url: '$baseUrl/orders/$orderId/status',
          body: {'_method': 'PATCH', 'status': status.trim()},
        );
        if (resStatus is Map && resStatus['message'] != null) {
          final msg = resStatus['message'].toString().trim();
          if (msg.isNotEmpty) lastMessage = msg;
        }
      }

      if (paymentStatus != null && paymentStatus.trim().isNotEmpty) {
        final resPayment = await _api.post(
          url: '$baseUrl/orders/$orderId/payment-status',
          body: {'_method': 'PATCH', 'payment_status': paymentStatus.trim()},
        );
        if (resPayment is Map && resPayment['message'] != null) {
          final msg = resPayment['message'].toString().trim();
          if (msg.isNotEmpty) lastMessage = msg;
        }
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: lastMessage ?? 'updated_successfully');
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }

  Future<dynamic> _payload(Map<String, dynamic> body, XFile? image) async {
    if (image == null) return body;
    return FormData.fromMap({
      ...body,
      'image': MultipartFile.fromBytes(await image.readAsBytes(), filename: image.name),
    });
  }

  Future<void> createBook({
    required String title,
    required String author,
    required int categoryId,
    required double price,
    required int quantity,
    String? description,
    XFile? image,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title.trim(),
        'author': author.trim(),
        'category_id': categoryId,
        'price': price,
        'quantity': quantity,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
      };

      final response = await _api.post(url: '$baseUrl/books', body: await _payload(body, image));

      String message = 'added_successfully';
      if (response is Map && response['message'] != null) {
        final msg = response['message'].toString().trim();
        if (msg.isNotEmpty) message = msg;
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: message);
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }

  Future<void> updateBook({
    required int bookId,
    required String title,
    required String author,
    required int categoryId,
    required double price,
    required int quantity,
    String? description,
    XFile? image,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title.trim(),
        'author': author.trim(),
        'category_id': categoryId,
        'price': price,
        'quantity': quantity,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
      };

      final response = await _api.post(
        url: '$baseUrl/books/$bookId',
        body: await _payload({...body, '_method': 'PUT'}, image),
      );

      String message = 'updated_successfully';
      if (response is Map && response['message'] != null) {
        final msg = response['message'].toString().trim();
        if (msg.isNotEmpty) message = msg;
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: message);
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }

  Future<void> deleteBook(int bookId) async {
    try {
      final response = await _api.delete(url: '$baseUrl/books/$bookId');

      String message = 'deleted_successfully';
      if (response is Map && response['message'] != null) {
        final msg = response['message'].toString().trim();
        if (msg.isNotEmpty) message = msg;
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: message);
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }

  Future<void> createCategory({required String nameAr, String? nameEn}) async {
    try {
      final ar = nameAr.trim();
      final en = (nameEn == null || nameEn.trim().isEmpty) ? ar : nameEn.trim();
      final response = await _api.post(
        url: '$baseUrl/categories',
        body: {'name_ar': ar, 'name_en': en},
      );

      String message = 'added_successfully';
      if (response is Map && response['message'] != null) {
        final msg = response['message'].toString().trim();
        if (msg.isNotEmpty) message = msg;
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: message);
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }

  Future<void> updateCategory({
    required int categoryId,
    required String nameAr,
    String? nameEn,
  }) async {
    try {
      final ar = nameAr.trim();
      final en = (nameEn == null || nameEn.trim().isEmpty) ? ar : nameEn.trim();
      final response = await _api.put(
        url: '$baseUrl/categories/$categoryId',
        body: {'name_ar': ar, 'name_en': en},
      );

      String message = 'updated_successfully';
      if (response is Map && response['message'] != null) {
        final msg = response['message'].toString().trim();
        if (msg.isNotEmpty) message = msg;
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: message);
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }

  Future<void> deleteCategory(int categoryId) async {
    try {
      final response = await _api.delete(
        url: '$baseUrl/categories/$categoryId',
      );

      String message = 'deleted_successfully';
      if (response is Map && response['message'] != null) {
        final msg = response['message'].toString().trim();
        if (msg.isNotEmpty) message = msg;
      }

      await loadAllData(showLoading: false);
      _emitLoaded(snackMessage: message);
    } catch (e) {
      _emitLoaded(snackMessage: _cleanError(e), isError: true);
    }
  }
}
