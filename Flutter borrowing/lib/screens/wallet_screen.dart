import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  List users = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _msg(Object m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$m')));

  Future<void> _load() async {
    try {
      final r = await Api().get(url: '$baseUrl/users');
      if (mounted) setState(() => users = r['users']);
    } catch (e) {
      if (mounted) _msg(e);
    }
  }

  Future<void> _charge(Map user) async {
    var text = '';
    final amount = await showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${user['name']}'),
        content: TextField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'amount'.tr()),
          onChanged: (v) => text = v,
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(c, double.tryParse(text)), child: Text('charge'.tr()))],
      ),
    );
    if (amount == null || amount <= 0) return;
    try {
      await Api().post(url: '$baseUrl/users/${user['id']}/wallet/charge', body: {'amount': amount});
      await _load();
    } catch (e) {
      if (mounted) _msg(e);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('wallet'.tr())),
        body: ListView(children: [
          for (final u in users)
            ListTile(
              title: Text('${u['name']}'),
              subtitle: Text('${u['phone']}\n${'balance'.tr()}: ${u['wallet_balance']}'),
              isThreeLine: true,
              trailing: IconButton(icon: const Icon(Icons.add_card), onPressed: () => _charge(u)),
            ),
        ]),
      );
}
