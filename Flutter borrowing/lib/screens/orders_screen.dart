import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../constants.dart';
import '../services/api.dart';
import '../cubits/orders/orders_cubit.dart';
import '../cubits/theme/theme_cubit.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => OrdersScreenState();
}

class OrdersScreenState extends State<OrdersScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);
  late final OrdersCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = OrdersCubit()..loadOrders();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void refresh() {
    _cubit.loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _cubit,
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: _primaryTeal,
              foregroundColor: Colors.white,
              title: Text(
                'my_orders'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  tooltip: 'toggle_theme'.tr(),
                  onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                ),
                IconButton(
                  icon: const Icon(Icons.language),
                  tooltip: 'change_language'.tr(),
                  onPressed: () {
                    final nextLocale = context.locale.languageCode == 'ar'
                        ? const Locale('en')
                        : const Locale('ar');
                    context.setLocale(nextLocale);
                  },
                ),
              ],
            ),
            body: BlocBuilder<OrdersCubit, OrdersState>(
              builder: (context, state) {
                if (state is OrdersLoading || state is OrdersInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryTeal),
                  );
                }

                if (state is OrdersFailure) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red.shade600,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.errMessage.tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<OrdersCubit>().loadOrders(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryTeal,
                              foregroundColor: Colors.white,
                            ),
                            child: Text('retry'.tr()),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final loaded = state as OrdersLoaded;

                return RefreshIndicator(
                  color: _primaryTeal,
                  onRefresh: () => context.read<OrdersCubit>().loadOrders(),
                  child: loaded.orders.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(48),
                          children: [Center(child: Text('no_orders'.tr()))],
                        )
                      : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: loaded.orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final rawOrder = loaded.orders[index];
                      final order = rawOrder is Map<String, dynamic>
                          ? rawOrder
                          : Map<String, dynamic>.from(rawOrder as Map);

                      final id = order['id']?.toString() ?? '';
                      final status = order['status']?.toString() ?? '';
                      final paymentStatus =
                          order['payment_status']?.toString() ?? '';
                      final location = order['location']?.toString() ?? '';
                      final totalPrice =
                          order['total_price']?.toString() ?? '0';
                      final items = order['items'] is List
                          ? order['items'] as List<dynamic>
                          : <dynamic>[];

                      return Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${'order_number'.tr()} #$id',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  Text(
                                    'st_$status'.tr(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _primaryTeal,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${'delivery_location'.tr()}: $location',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${'payment_status'.tr()}: ${'st_$paymentStatus'.tr()}  •  ${'total_price'.tr()}: $totalPrice',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (status == 'sent')
                                FilledButton(
                                  onPressed: () async {
                                    final messenger = ScaffoldMessenger.of(context);
                                    try {
                                      await Api().patch(url: '$baseUrl/orders/$id/status', body: {'status': 'received'});
                                      _cubit.loadOrders();
                                    } catch (e) {
                                      messenger.showSnackBar(SnackBar(content: Text('$e')));
                                    }
                                  },
                                  child: Text('confirm_receipt'.tr()),
                                ),
                              if (items.isNotEmpty) ...[
                                const Divider(height: 18),
                                ...items.map((rawItem) {
                                  final item = rawItem is Map<String, dynamic>
                                      ? rawItem
                                      : Map<String, dynamic>.from(
                                          rawItem as Map,
                                        );
                                  final bookMap = item['book'] is Map
                                      ? Map<String, dynamic>.from(
                                          item['book'] as Map,
                                        )
                                      : <String, dynamic>{};
                                  final bookTitle =
                                      bookMap['title']?.toString() ??
                                      '${'book_id'.tr()}: ${item['book_id']}';
                                  final qty =
                                      item['quantity']?.toString() ?? '1';
                                  final returnDate =
                                      item['return_date']?.toString() ?? '';

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '• $bookTitle (${'quantity'.tr()}: $qty)${returnDate.isNotEmpty ? ' — ${'return_date'.tr()}: $returnDate' : ''}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
