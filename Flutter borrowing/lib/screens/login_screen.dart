import 'package:borrowing_books_app/screens/admin_screen.dart';
import 'package:borrowing_books_app/screens/main_shell_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import '../cubits/login/login_cubit.dart';
import '../cubits/theme/theme_cubit.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? headerImageAsset;
  final VoidCallback? onRegisterTap;
  final void Function(String role)? onLoginSuccess;

  const LoginScreen({
    super.key,
    this.headerImageAsset,
    this.onRegisterTap,
    this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  static const Color _primaryTeal = Color(0xFF00A8B5);
  static const Color _darkTeal = Color(0xFF007C91);

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginCubit>().login(
      phone: _phoneController.text,
      password: _passwordController.text,
    );
  }

  void _openRegister(BuildContext context) {
    if (widget.onRegisterTap != null) {
      widget.onRegisterTap!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      );
    }
  }

  void _handleLoginSuccess(BuildContext context, LoginSuccess state) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.message.isNotEmpty ? state.message : 'login_success'.tr(),
        ),
      ),
    );

    if (widget.onLoginSuccess != null) {
      widget.onLoginSuccess!(state.role);
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => state.role == 'admin'
            ? const AdminScreen()
            : MainShellScreen(role: state.role),
      ),
    );
  }

  Widget _buildHeaderIllustration() {
    if (widget.headerImageAsset != null &&
        widget.headerImageAsset!.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          widget.headerImageAsset!,
          width: 108,
          height: 108,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultHeaderBadge(),
        ),
      );
    }
    return _defaultHeaderBadge();
  }

  Widget _defaultHeaderBadge() {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: const Icon(
        Icons.auto_stories_rounded,
        size: 52,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.cardColor;
    final fieldFillColor = isDark
        ? const Color(0xFF24323F)
        : const Color(0xFFF5F8FA);
    final titleColor = isDark ? Colors.white : const Color(0xFF1A252F);
    final mutedColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return BlocProvider(
      create: (_) => LoginCubit(),
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            _handleLoginSuccess(context, state);
          } else if (state is LoginFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errMessage),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is LoginLoading;

          return Scaffold(
            backgroundColor: _primaryTeal,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            isDark ? Icons.light_mode : Icons.dark_mode,
                            color: Colors.white,
                          ),
                          tooltip: 'toggle_theme'.tr(),
                          onPressed: isLoading
                              ? null
                              : () => context.read<ThemeCubit>().toggleTheme(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.language, color: Colors.white),
                          tooltip: 'change_language'.tr(),
                          onPressed: isLoading
                              ? null
                              : () {
                                  final nextLocale =
                                      context.locale.languageCode == 'ar'
                                      ? const Locale('en')
                                      : const Locale('ar');
                                  context.setLocale(nextLocale);
                                },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 6, 22, 22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'welcome_login'.tr(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'login_subtitle'.tr(),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        _buildHeaderIllustration(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'login'.tr(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'no_account'.tr(),
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => _openRegister(context),
                                    child: Text(
                                      'create_account'.tr(),
                                      style: TextStyle(
                                        color: isDark
                                            ? const Color(0xFF4DD0E1)
                                            : _darkTeal,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _phoneController,
                                enabled: !isLoading,
                                keyboardType: TextInputType.phone,
                                textDirection: ui.TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText: 'phone'.tr(),
                                  hintText: 'phone_hint'.tr(),
                                  prefixIcon: const Icon(Icons.phone_android),
                                  filled: true,
                                  fillColor: fieldFillColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'phone_required'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                enabled: !isLoading,
                                obscureText: _obscurePassword,
                                textDirection: ui.TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText: 'password'.tr(),
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  filled: true,
                                  fillColor: fieldFillColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'password_required'.tr();
                                  }
                                  return null;
                                },
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const ForgotPasswordScreen(),
                                            ),
                                          ),
                                  child: Text(
                                    context.locale.languageCode == 'ar'
                                        ? 'نسيت كلمة المرور؟'
                                        : 'Forgot Password?',
                                    style: TextStyle(
                                      color: isDark
                                          ? const Color(0xFF4DD0E1)
                                          : _darkTeal,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => _submitLogin(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryTeal,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'enter'.tr(),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}