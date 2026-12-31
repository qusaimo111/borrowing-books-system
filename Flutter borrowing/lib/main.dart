import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/theme/theme_cubit.dart';
import 'screens/admin_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell_screen.dart';
import 'services/auth_storage.dart';
import 'services/fcm_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await FcmService.init();

  final savedToken = await AuthStorage.getToken();
  final savedRole = await AuthStorage.getRole();

  Widget initialScreen = const LoginScreen();
  if (savedToken != null && savedToken.trim().isNotEmpty) {
    if (savedRole?.toLowerCase() == 'admin') {
      initialScreen = const AdminScreen();
    } else {
      initialScreen = const MainShellScreen();
    }
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      child: BlocProvider(
        create: (_) => ThemeCubit(),
        child: BorrowingBooksApp(initialScreen: initialScreen),
      ),
    ),
  );
}

class BorrowingBooksApp extends StatelessWidget {
  final Widget initialScreen;

  const BorrowingBooksApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: FcmService.messengerKey,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          themeMode: themeMode,
          theme: ThemeCubit.lightTheme,
          darkTheme: ThemeCubit.darkTheme,
          home: initialScreen,
        );
      },
    );
  }
}