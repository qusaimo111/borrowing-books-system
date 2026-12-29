import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';
import '../widgets/book_image.dart';
import 'cart_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final Map<String, dynamic> book;
  const BookDetailScreen({super.key, required this.book});
  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Map<String, dynamic> book = widget.book;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _msg(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m.tr())));

  Future<void> _load() async {
    try {
      final r = await Api().get(url: '$baseUrl/books/${widget.book['id']}');
      if (mounted) setState(() => book = Map<String, dynamic>.from(r['book']));
    } catch (_) {}
  }

  Future<void> _favorite() async {
    try {
      final r = await Api().post(url: '$baseUrl/favorites/${book['id']}/toggle');
      if (!mounted) return;
      setState(() => book['is_favorited'] = r['is_favorited']);
      _msg('${r['message']}');
    } catch (e) {
      if (mounted) _msg('$e'.replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final stock = int.tryParse('${book['quantity']}') ?? 0;
    final fav = book['is_favorited'] == true || book['is_favorited'] == 1;
    return Scaffold(
      appBar: AppBar(title: Text('book_details'.tr()), actions: [
        IconButton(icon: Icon(fav ? Icons.favorite : Icons.favorite_border), onPressed: _favorite),
        IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: BookImage(book['image_url'], size: 160)),
        const SizedBox(height: 16),
        Text('${book['title']}', style: Theme.of(context).textTheme.headlineSmall),
        Text('${'author'.tr()}: ${book['author']}'),
        Text('${'price'.tr()}: ${book['price']}'),
        Text('${'available'.tr()}: $stock'),
        const SizedBox(height: 12),
        Text('${book['description'] ?? ''}'),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: stock == 0
              ? null
              : () {
                  final found = cart.where((i) => i['book']['id'] == book['id']);
                  if (found.isEmpty) {
                    cart.add({'book': book, 'qty': 1});
                  } else if (found.first['qty'] < stock) {
                    found.first['qty']++;
                  }
                  _msg('added_to_cart');
                },
          child: Text('add_to_cart'.tr()),
        ),
      ]),
    );
  }
}
