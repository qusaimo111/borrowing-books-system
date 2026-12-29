import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/book_detail/book_detail_cubit.dart';

class BookDetailScreen extends StatefulWidget {
  final Map<String, dynamic> book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _paymentController = TextEditingController();
  final _returnDateController = TextEditingController();

  late int _availableQuantity;
  int _quantity = 1;
  bool _orderCreated = false;

  int get _bookId {
    final raw = widget.book['id'];
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }

  double get _price {
    final raw = widget.book['price'];
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '0') ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    final raw = widget.book['quantity'];
    final parsed = raw is int ? raw : int.tryParse(raw?.toString() ?? '0') ?? 0;
    _availableQuantity = parsed < 0 ? 0 : parsed;
    _quantity = _availableQuantity > 0 ? 1 : 0;
  }

  @override
  void dispose() {
    _locationController.dispose();
    _paymentController.dispose();
    _returnDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.book['title']?.toString() ?? '';
    final author = widget.book['author']?.toString() ?? '';
    final description = widget.book['description']?.toString() ?? '';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final outOfStock = _availableQuantity <= 0;

    return BlocProvider(
      create: (_) => BookDetailCubit(),
      child: Builder(
        builder: (context) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                Navigator.of(context).pop(_orderCreated);
              }
            },
            child: Scaffold(
              appBar: AppBar(
                backgroundColor: _primaryTeal,
                foregroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(_orderCreated),
                ),
                title: Text(
                  'book_details'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                actions: [
                  BlocBuilder<BookDetailCubit, BookDetailState>(
                    builder: (context, state) {
                      final cubit = context.read<BookDetailCubit>();
                      return IconButton(
                        icon: Icon(
                          cubit.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                        ),
                        onPressed: () => cubit.toggleFavorite(bookId: _bookId),
                      );
                    },
                  ),
                ],
              ),
              body: BlocConsumer<BookDetailCubit, BookDetailState>(
                listener: (context, state) {
                  if (state is BookDetailOrderSuccess) {
                    setState(() {
                      _orderCreated = true;
                      _availableQuantity = (_availableQuantity - _quantity)
                          .clamp(0, 999999);
                      _quantity = _availableQuantity > 0 ? 1 : 0;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message.tr()),
                        backgroundColor: Colors.green.shade700,
                      ),
                    );
                  } else if (state is BookDetailFavoriteToggled) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message.tr()),
                        backgroundColor: _primaryTeal,
                      ),
                    );
                  } else if (state is BookDetailFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errMessage.tr()),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final isSubmitting = state is BookDetailSubmitting;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 78,
                                      decoration: BoxDecoration(
                                        color: _primaryTeal.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.menu_book_rounded,
                                        color: _primaryTeal,
                                        size: 34,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${'author'.tr()}: $author',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: isDark
                                                  ? Colors.grey.shade400
                                                  : Colors.grey.shade700,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${'price'.tr()}: $_price  •  ${'available'.tr()}: $_availableQuantity',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                              color: outOfStock
                                                  ? Colors.red.shade600
                                                  : _primaryTeal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (description.isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  Text(
                                    description,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'borrow_request'.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('quantity'.tr()),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                            onPressed:
                                                !outOfStock && _quantity > 1
                                                ? () => setState(
                                                    () => _quantity--,
                                                  )
                                                : null,
                                          ),
                                          Text(
                                            '$_quantity',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                            ),
                                            onPressed:
                                                !outOfStock &&
                                                    _quantity <
                                                        _availableQuantity
                                                ? () => setState(
                                                    () => _quantity++,
                                                  )
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: _locationController,
                                    enabled: !outOfStock && !isSubmitting,
                                    decoration: InputDecoration(
                                      labelText: 'delivery_location'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'field_required'.tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _paymentController,
                                    enabled: !outOfStock && !isSubmitting,
                                    decoration: InputDecoration(
                                      labelText: 'payment_info'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'field_required'.tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _returnDateController,
                                    enabled: !outOfStock && !isSubmitting,
                                    decoration: InputDecoration(
                                      labelText: 'return_date'.tr(),
                                      hintText: 'YYYY-MM-DD',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    '${'total_price'.tr()}: ${(_price * _quantity).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: _primaryTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: isSubmitting || outOfStock
                                        ? null
                                        : () {
                                            if (_formKey.currentState!
                                                .validate()) {
                                              context
                                                  .read<BookDetailCubit>()
                                                  .createBorrowOrder(
                                                    bookId: _bookId,
                                                    price: _price,
                                                    quantity: _quantity,
                                                    location:
                                                        _locationController
                                                            .text,
                                                    paymentInfo:
                                                        _paymentController.text,
                                                    returnDate:
                                                        _returnDateController
                                                            .text,
                                                  );
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _primaryTeal,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: isSubmitting
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            'confirm_borrow'.tr(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
