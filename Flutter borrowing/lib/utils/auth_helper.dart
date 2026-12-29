import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../screens/cart_screen.dart';
import '../constants.dart';
import '../screens/login_screen.dart';
import '../services/api.dart';
import '../services/auth_storage.dart';

Future<void> performLogout(BuildContext context) async {
  try {
    await Api().post(url: '$baseUrl/logout', body: {});
  } catch (_) {}

  await AuthStorage.clearSession();
  cart.clear();

  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

Widget buildLogoutIconButton(BuildContext context) {
  return IconButton(
    icon: const Icon(Icons.logout),
    tooltip: 'logout'.tr(),
    onPressed: () => performLogout(context),
  );
}
