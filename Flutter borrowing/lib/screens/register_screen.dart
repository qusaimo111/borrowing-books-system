import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import '../cubits/register/register_cubit.dart';
import '../cubits/theme/theme_cubit.dart';
import 'main_shell_screen.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String? headerImageAsset;
  final VoidCallback? onLoginTap;
  final void Function(String role, bool hasToken)? onRegisterSuccess;

  const RegisterScreen({
    super.key,
    this.headerImageAsset,
    this.onLoginTap,
    this.onRegisterSuccess,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  static const Color _primaryTeal = Color(0xFF00A8B5);
  static const Color _darkTeal = Color(0xFF007C91);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitRegister(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<RegisterCubit>().register(
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
      location: _locationController.text,
    );
  }

  void _goToLogin(BuildContext context) {
    if (widget.onLoginTap != null) {
      widget.onLoginTap!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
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
        Icons.person_add_alt_1_rounded,
        size: 50,
        color: Colors.white,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    required Color fillColor,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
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
      create: (_) => RegisterCubit(),
      child: BlocConsumer<RegisterCubit, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message.isNotEmpty
                      ? state.message
                      : 'register_success'.tr(),
                ),
              ),
            );
            if (widget.onRegisterSuccess != null) {
              widget.onRegisterSuccess!(state.role, true);
            } else {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => MainShellScreen(role: state.role),
                ),
                (_) => false,
              );
            }
          } else if (state is RegisterOtpRequired) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OtpScreen(email: state.email),
              ),
            );
          } else if (state is RegisterFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errMessage),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is RegisterLoading;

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
                    padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'register_title'.tr(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'register_subtitle'.tr(),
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
                        padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'borrower_info'.tr(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'have_account'.tr(),
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => _goToLogin(context),
                                    child: Text(
                                      'login'.tr(),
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
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _nameController,
                                enabled: !isLoading,
                                decoration: _fieldDecoration(
                                  label: 'full_name'.tr(),
                                  icon: Icons.person_outline,
                                  fillColor: fieldFillColor,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'name_required'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _phoneController,
                                enabled: !isLoading,
                                keyboardType: TextInputType.phone,
                                textDirection: ui.TextDirection.ltr,
                                decoration: _fieldDecoration(
                                  label: 'phone'.tr(),
                                  hint: 'phone_hint'.tr(),
                                  icon: Icons.phone_android,
                                  fillColor: fieldFillColor,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'phone_required'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _emailController,
                                enabled: !isLoading,
                                keyboardType: TextInputType.emailAddress,
                                textDirection: ui.TextDirection.ltr,
                                decoration: _fieldDecoration(
                                  label: context.locale.languageCode == 'ar'
                                      ? 'البريد الإلكتروني'
                                      : 'Email',
                                  hint: 'example@gmail.com',
                                  icon: Icons.email_outlined,
                                  fillColor: fieldFillColor,
                                ),
                                validator: (value) {
                                  if (value == null ||
                                      value.trim().isEmpty ||
                                      !value.contains('@')) {
                                    return context.locale.languageCode == 'ar'
                                        ? 'الرجاء إدخال بريد إلكتروني صحيح'
                                        : 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _locationController,
                                enabled: !isLoading,
                                decoration: _fieldDecoration(
                                  label: 'location'.tr(),
                                  hint: 'location_hint'.tr(),
                                  icon: Icons.location_on_outlined,
                                  fillColor: fieldFillColor,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'location_required'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                enabled: !isLoading,
                                obscureText: _obscurePassword,
                                textDirection: ui.TextDirection.ltr,
                                decoration: _fieldDecoration(
                                  label: 'password'.tr(),
                                  icon: Icons.lock_outline,
                                  fillColor: fieldFillColor,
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
                                  if (value.length < 6) {
                                    return 'password_min'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _confirmPasswordController,
                                enabled: !isLoading,
                                obscureText: _obscureConfirmPassword,
                                textDirection: ui.TextDirection.ltr,
                                decoration: _fieldDecoration(
                                  label: 'confirm_password'.tr(),
                                  icon: Icons.lock_reset_outlined,
                                  fillColor: fieldFillColor,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscureConfirmPassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscureConfirmPassword =
                                            !_obscureConfirmPassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'confirm_password_required'.tr();
                                  }
                                  if (value != _passwordController.text) {
                                    return 'passwords_not_match'.tr();
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 22),
                              SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => _submitRegister(context),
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
                                          'create_account'.tr(),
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