import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial());

  final Api _api = Api();

  Future<void> loadOrders() async {
    emit(OrdersLoading());
    try {
      final response = await _api.get(url: '$baseUrl/orders');
      List<dynamic> ordersList = [];

      if (response is List) {
        ordersList = response;
      } else if (response is Map) {
        if (response['data'] is List) {
          ordersList = response['data'] as List<dynamic>;
        } else if (response['orders'] is List) {
          ordersList = response['orders'] as List<dynamic>;
        }
      }

      emit(OrdersLoaded(ordersList));
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      emit(OrdersFailure(errorText));
    }
  }
}
