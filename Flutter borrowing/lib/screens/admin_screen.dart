import 'package:image_picker/image_picker.dart';
import 'package:borrowing_books_app/screens/notifications_screen.dart';
import 'package:borrowing_books_app/screens/reports_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wallet_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/admin/admin_cubit.dart';
import '../widgets/book_image.dart';
import '../widgets/more_menu.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  int _tabIndex = 0;
  late final AdminCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = AdminCubit()..loadAllData();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  int _toInt(dynamic val, {int fallback = 0}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }

  double _toDouble(dynamic val, {double fallback = 0.0}) {
    if (val is double) return val;
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '') ?? fallback;
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }

  String _categoryName(BuildContext context, Map<String, dynamic> cat, int id) {
    final isAr = context.locale.languageCode == 'ar';
    final keys = isAr
        ? ['name_ar', 'name_en', 'name', 'title', 'category_name']
        : ['name_en', 'name_ar', 'name', 'title', 'category_name'];

    for (final key in keys) {
      final val = cat[key]?.toString().trim();
      if (val != null && val.isNotEmpty) {
        return val;
      }
    }
    return '#$id';
  }

  String _localizeOrderField(BuildContext context, String value) {
    final isAr = context.locale.languageCode == 'ar';
    switch (value.trim().toLowerCase()) {
      case 'preparing':
        return isAr ? 'قيد التجهيز' : 'preparing';
      case 'sent':
        return isAr ? 'تم الإرسال' : 'sent';
      case 'received':
        return isAr ? 'تم الاستلام' : 'received';
      case 'unpaid':
        return isAr ? 'غير مدفوع' : 'unpaid';
      case 'paid':
        return isAr ? 'مدفوع' : 'paid';
      default:
        return value;
    }
  }

  void _showSafeSnackBar(BuildContext context, String text, bool isError) {
    if (!mounted) return;
    final knownKeys = {
      'updated_successfully',
      'added_successfully',
      'deleted_successfully',
    };
    final displayText = knownKeys.contains(text) ? text.tr() : text;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(displayText),
          backgroundColor: isError
              ? Colors.red.shade700
              : Colors.green.shade700,
        ),
      );
    });
  }

  Future<void> _showOrderDialog(
    BuildContext context,
    Map<String, dynamic> order,
  ) async {
    final orderId = _toInt(order['id']);
    final statuses = ['preparing', 'sent', 'received'];
    final paymentStatuses = ['unpaid', 'paid'];

    String selectedStatus = order['status']?.toString() ?? 'preparing';
    if (!statuses.contains(selectedStatus)) {
      selectedStatus = 'preparing';
    }

    String selectedPayment = order['payment_status']?.toString() ?? 'unpaid';
    if (!paymentStatuses.contains(selectedPayment)) {
      selectedPayment = 'unpaid';
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('${'order_number'.tr()} #$orderId'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                decoration: InputDecoration(
                  labelText: 'order_status'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: statuses
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(_localizeOrderField(dialogContext, s)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) selectedStatus = val;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedPayment,
                decoration: InputDecoration(
                  labelText: 'payment_status'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: paymentStatuses
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(_localizeOrderField(dialogContext, p)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) selectedPayment = val;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final nextStatus = selectedStatus;
                final nextPayment = selectedPayment;
                Navigator.of(dialogContext).pop();
                if (mounted) {
                  _cubit.updateOrderStatus(
                    orderId: orderId,
                    status: nextStatus,
                    paymentStatus: nextPayment,
                  );
                }
              },
              child: Text('save'.tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showBookDialog(
    BuildContext context,
    List<dynamic> categories, {
    Map<String, dynamic>? existingBook,
  }) async {
    final isEdit = existingBook != null;
    final titleCtrl = TextEditingController(
      text: existingBook?['title']?.toString() ?? '',
    );
    final authorCtrl = TextEditingController(
      text: existingBook?['author']?.toString() ?? '',
    );
    final priceCtrl = TextEditingController(
      text: existingBook?['price']?.toString() ?? '',
    );
    final qtyCtrl = TextEditingController(
      text: existingBook?['quantity']?.toString() ?? '1',
    );
    final descCtrl = TextEditingController(
      text: existingBook?['description']?.toString() ?? '',
    );

    final categoryList = categories.map(_asMap).toList();
    int selectedCatId = existingBook != null
        ? _toInt(existingBook['category_id'], fallback: 0)
        : (categoryList.isNotEmpty ? _toInt(categoryList.first['id']) : 1);

    if (selectedCatId == 0 && categoryList.isNotEmpty) {
      selectedCatId = _toInt(categoryList.first['id']);
    }

    final formKey = GlobalKey<FormState>();
    XFile? image;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEdit ? 'edit_book'.tr() : 'add_book'.tr()),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: 'book_title'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'field_required'.tr()
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: authorCtrl,
                    decoration: InputDecoration(
                      labelText: 'author'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'field_required'.tr()
                        : null,
                  ),
                  const SizedBox(height: 10),
                  if (categoryList.isNotEmpty)
                    DropdownButtonFormField<int>(
                      initialValue: selectedCatId,
                      decoration: InputDecoration(
                        labelText: 'category'.tr(),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: categoryList.map((cat) {
                        final id = _toInt(cat['id']);
                        final name = _categoryName(dialogContext, cat, id);
                        return DropdownMenuItem<int>(
                          value: id,
                          child: Text(name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) selectedCatId = val;
                      },
                    ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'price'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'field_required'.tr();
                      }
                      if (double.tryParse(v.trim()) == null) {
                        return 'invalid_number'.tr();
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'quantity'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'field_required'.tr();
                      }
                      if (int.tryParse(v.trim()) == null) {
                        return 'invalid_number'.tr();
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'description'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  StatefulBuilder(
                    builder: (_, refresh) => TextButton.icon(
                      icon: const Icon(Icons.image),
                      label: Text(image?.name ?? 'pick_image'.tr()),
                      onPressed: () async {
                        final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 80);
                        if (x != null) refresh(() => image = x);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final catId = selectedCatId;
                final price = _toDouble(priceCtrl.text.trim());
                final qty = _toInt(qtyCtrl.text.trim());
                final titleVal = titleCtrl.text;
                final authorVal = authorCtrl.text;
                final descVal = descCtrl.text;
                final bookIdVal = existingBook != null
                    ? _toInt(existingBook['id'])
                    : 0;

                Navigator.of(dialogContext).pop();

                if (mounted) {
                  if (isEdit) {
                    _cubit.updateBook(
                      bookId: bookIdVal,
                      title: titleVal,
                      author: authorVal,
                      categoryId: catId,
                      price: price,
                      quantity: qty,
                      description: descVal,
                      image: image,
                    );
                  } else {
                    _cubit.createBook(
                      title: titleVal,
                      author: authorVal,
                      categoryId: catId,
                      price: price,
                      quantity: qty,
                      description: descVal,
                      image: image,
                    );
                  }
                }
              },
              child: Text('save'.tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCategoryDialog(
    BuildContext context, {
    Map<String, dynamic>? existingCategory,
  }) async {
    final isEdit = existingCategory != null;
    final nameArCtrl = TextEditingController(
      text:
          existingCategory?['name_ar']?.toString() ??
          existingCategory?['name']?.toString() ??
          '',
    );
    final nameEnCtrl = TextEditingController(
      text: existingCategory?['name_en']?.toString() ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEdit ? 'edit_category'.tr() : 'add_category'.tr()),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameArCtrl,
                  decoration: InputDecoration(
                    labelText: '${'category_name'.tr()} (AR)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'field_required'.tr()
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: nameEnCtrl,
                  decoration: InputDecoration(
                    labelText: '${'category_name'.tr()} (EN)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final arVal = nameArCtrl.text;
                final enVal = nameEnCtrl.text;
                final catIdVal = existingCategory != null
                    ? _toInt(existingCategory['id'])
                    : 0;

                Navigator.of(dialogContext).pop();

                if (mounted) {
                  if (isEdit) {
                    _cubit.updateCategory(
                      categoryId: catIdVal,
                      nameAr: arVal,
                      nameEn: enVal,
                    );
                  } else {
                    _cubit.createCategory(nameAr: arVal, nameEn: enVal);
                  }
                }
              },
              child: Text('save'.tr()),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(String name, VoidCallback onConfirm) async {
    final isAr = context.locale.languageCode == 'ar';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(isAr ? 'تأكيد الحذف' : 'Confirm delete'),
        content: Text(isAr ? 'هل تريد حذف "$name"؟' : 'Delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(c, true),
            child: Text(isAr ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) onConfirm();
  }

  Widget _buildOrdersTab(List<dynamic> orders, bool isDark) {
    if (orders.isEmpty) {
      return Center(child: Text('no_orders'.tr()));
    }

    return ListView.separated(
      key: const PageStorageKey('admin_orders'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = _asMap(orders[index]);
        final id = order['id']?.toString() ?? '';
        final status = order['status']?.toString() ?? '';
        final paymentStatus = order['payment_status']?.toString() ?? '';
        final location = order['location']?.toString() ?? '';
        final totalPrice = order['total_price']?.toString() ?? '0';
        final stockDeducted =
            order['stock_deducted'] == true ||
            order['stock_deducted'].toString() == '1';
        final userMap = _asMap(order['user']);
        final userName = userMap['name']?.toString() ?? '';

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${'order_number'.tr()} #$id${userName.isNotEmpty ? ' • $userName' : ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _localizeOrderField(context, status),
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
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${'payment_status'.tr()}: ${_localizeOrderField(context, paymentStatus)} • ${'total_price'.tr()}: $totalPrice',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${'stock_deducted'.tr()}: ${stockDeducted ? 'yes'.tr() : 'no'.tr()}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: stockDeducted
                        ? Colors.green.shade700
                        : Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: OutlinedButton.icon(
                    onPressed: () => _showOrderDialog(context, order),
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: Text('update_order'.tr()),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBooksTab(
    List<dynamic> books,
    List<dynamic> categories,
    bool isDark,
  ) {
    if (books.isEmpty) {
      return Center(child: Text('no_books'.tr()));
    }

    return ListView.separated(
      key: const PageStorageKey('admin_books'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: books.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final book = _asMap(books[index]);
        final bookId = _toInt(book['id']);
        final title = book['title']?.toString() ?? '';
        final author = book['author']?.toString() ?? '';
        final price = book['price']?.toString() ?? '0';
        final qty = _toInt(book['quantity']);

        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: BookImage(book['image_url'], size: 40),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '$author • ${'price'.tr()}: $price • ${'available'.tr()}: $qty',
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: _primaryTeal),
                  onPressed: () =>
                      _showBookDialog(context, categories, existingBook: book),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: bookId > 0
                      ? () => _confirmDelete(title, () => _cubit.deleteBook(bookId))
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoriesTab(List<dynamic> categories) {
    if (categories.isEmpty) {
      return Center(child: Text('no_categories'.tr()));
    }

    return ListView.separated(
      key: const PageStorageKey('admin_categories'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final cat = _asMap(categories[index]);
        final catId = _toInt(cat['id']);
        final name = _categoryName(context, cat, catId);

        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.category_outlined, color: _primaryTeal),
            title: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: _primaryTeal),
                  onPressed: () =>
                      _showCategoryDialog(context, existingCategory: cat),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: catId > 0
                      ? () => _confirmDelete(name, () => _cubit.deleteCategory(catId))
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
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
                'admin_dashboard'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 22,
                  icon: const Icon(Icons.notifications_outlined),
                  tooltip: context.locale.languageCode == 'ar'
                      ? 'الإشعارات'
                      : 'Notifications',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(isAdmin: true),
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 22,
                  icon: const Icon(Icons.bar_chart_rounded),
                  tooltip: context.locale.languageCode == 'ar'
                      ? 'التقارير'
                      : 'Reports',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ReportsScreen()),
                  ),
                ),
                MoreMenu(
                  onWallet: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WalletScreen()),
                  ),
                  onRefresh: () => _cubit.loadAllData(),
                ),
              ],
            ),
            body: BlocConsumer<AdminCubit, AdminState>(
              listener: (context, state) {
                if (state is AdminLoaded &&
                    state.snackMessage != null) {
                  _showSafeSnackBar(
                    context,
                    state.snackMessage!,
                    state.isError,
                  );
                }
              },
              builder: (context, state) {
                if (state is AdminLoading || state is AdminInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryTeal),
                  );
                }

                if (state is AdminFailure) {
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
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _cubit.loadAllData(),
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

                final loaded = state as AdminLoaded;

                Widget activeTab;
                if (_tabIndex == 0) {
                  activeTab = _buildOrdersTab(loaded.orders, isDark);
                } else if (_tabIndex == 1) {
                  activeTab = _buildBooksTab(
                    loaded.books,
                    loaded.categories,
                    isDark,
                  );
                } else {
                  activeTab = _buildCategoriesTab(loaded.categories);
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: Text('orders'.tr()),
                              selected: _tabIndex == 0,
                              selectedColor: _primaryTeal,
                              labelStyle: TextStyle(
                                color: _tabIndex == 0 ? Colors.white : null,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) => setState(() => _tabIndex = 0),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: Text('books'.tr()),
                              selected: _tabIndex == 1,
                              selectedColor: _primaryTeal,
                              labelStyle: TextStyle(
                                color: _tabIndex == 1 ? Colors.white : null,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) => setState(() => _tabIndex = 1),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: Text('categories'.tr()),
                              selected: _tabIndex == 2,
                              selectedColor: _primaryTeal,
                              labelStyle: TextStyle(
                                color: _tabIndex == 2 ? Colors.white : null,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) => setState(() => _tabIndex = 2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => _cubit.loadAllData(showLoading: false),
                        child: activeTab,
                      ),
                    ),
                  ],
                );
              },
            ),
            floatingActionButton: _tabIndex == 0
                ? null
                : BlocBuilder<AdminCubit, AdminState>(
                    builder: (context, state) {
                      final categories = state is AdminLoaded
                          ? state.categories
                          : const <dynamic>[];
                      return FloatingActionButton(
                        backgroundColor: _primaryTeal,
                        foregroundColor: Colors.white,
                        onPressed: () {
                          if (_tabIndex == 1) {
                            _showBookDialog(context, categories);
                          } else if (_tabIndex == 2) {
                            _showCategoryDialog(context);
                          }
                        },
                        child: const Icon(Icons.add),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
