part of 'orders_cubit.dart';

sealed class OrdersState {}

final class OrdersInitial extends OrdersState {}

final class OrdersLoading extends OrdersState {}

final class OrdersLoaded extends OrdersState {
  final List<dynamic> orders;

  OrdersLoaded(this.orders);
}

final class OrdersFailure extends OrdersState {
  final String errMessage;

  OrdersFailure(this.errMessage);
}
