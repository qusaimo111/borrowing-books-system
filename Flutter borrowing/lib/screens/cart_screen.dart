import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';
import '../widgets/book_image.dart';

final List<Map<String, dynamic>> cart = [];

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _location = TextEditingController();
  bool _busy = false;
  double? _balance;

  double get _total => cart.fold(0.0, (sum, i) => sum + (double.tryParse('${i['book']['price']}') ?? 0) * i['qty']);

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    try {
      final r = await Api().get(url: '$baseUrl/profile');
      if (mounted) setState(() => _balance = double.tryParse('${r['user']['wallet_balance']}') ?? 0);
    } catch (_) {}
  }

  void _msg(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m.tr())));

  Future<void> _pick(Map<String, dynamic> item) async {
    final first = DateTime.now().add(const Duration(days: 1));
    final d = await showDatePicker(context: context, initialDate: first, firstDate: first, lastDate: first.add(const Duration(days: 365)));
    if (d != null && mounted) setState(() => item['date'] = d.toIso8601String().substring(0, 10));
  }

  Future<void> _send() async {
    if (_location.text.trim().isEmpty) return _msg('location_required');
    if (cart.any((i) => i['date'] == null)) return _msg('dates_required');
    if (_balance != null && _balance! < _total) return _msg('low_balance');
    setState(() => _busy = true);
    try {
      await Api().post(url: '$baseUrl/orders', body: {
        'location': _location.text.trim(),
        'payment_info': 'wallet',
        'items': [for (final i in cart) {'book_id': i['book']['id'], 'quantity': i['qty'], 'return_date': i['date']}],
      });
      cart.clear();
      await _loadBalance();
      if (mounted) _msg('order_success');
    } catch (e) {
      if (mounted) _msg(e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('cart'.tr())),
        body: cart.isEmpty
            ? Center(child: Text('cart_empty'.tr()))
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final i in cart)
                  Card(
                    child: ListTile(
                      leading: BookImage(i['book']['image_url'], size: 40),
                      title: Text('${i['book']['title']} × ${i['qty']}'),
                      subtitle: TextButton.icon(
                        onPressed: () => _pick(i),
                        icon: const Icon(Icons.date_range),
                        label: Text(i['date'] ?? 'pick_date'.tr()),
                      ),
                      trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => cart.remove(i))),
                    ),
                  ),
                TextField(controller: _location, decoration: InputDecoration(labelText: 'delivery_location'.tr())),
                const SizedBox(height: 12),
                Text('${'total'.tr()}: ${_total.toStringAsFixed(0)}'),
                Text('${'balance'.tr()}: ${_balance?.toStringAsFixed(0) ?? '...'}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _send,
                  child: _busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text('confirm_borrow'.tr()),
                ),
              ]),
      );
}
