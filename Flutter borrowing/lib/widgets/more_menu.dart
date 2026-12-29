import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/theme/theme_cubit.dart';
import '../utils/auth_helper.dart';

/// قائمة ⋮ تجمع الأزرار الثانوية حتى لا يزدحم الشريط العلوي.
class MoreMenu extends StatelessWidget {
  final VoidCallback? onWallet;
  final VoidCallback? onRefresh;

  const MoreMenu({super.key, this.onWallet, this.onRefresh});

  PopupMenuItem<VoidCallback> _item(IconData icon, String label, VoidCallback action) {
    return PopupMenuItem<VoidCallback>(
      value: action,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopupMenuButton<VoidCallback>(
      icon: const Icon(Icons.more_vert, size: 22),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (onWallet != null) _item(Icons.account_balance_wallet_outlined, 'wallet'.tr(), onWallet!),
        if (onRefresh != null) _item(Icons.refresh, 'retry'.tr(), onRefresh!),
        _item(isDark ? Icons.light_mode : Icons.dark_mode, 'toggle_theme'.tr(),
            () => context.read<ThemeCubit>().toggleTheme()),
        _item(Icons.language, 'change_language'.tr(), () {
          context.setLocale(Locale(context.locale.languageCode == 'ar' ? 'en' : 'ar'));
        }),
        _item(Icons.logout, 'logout'.tr(), () => performLogout(context)),
      ],
    );
  }
}
