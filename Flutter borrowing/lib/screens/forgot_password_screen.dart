import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _api = Api();

  bool _codeSent = false;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMsg(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        ),
      );
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final res = await _api.post(
        url: '$baseUrl/forgot-password',
        body: {'email': _emailController.text.trim()},
      );
      final msg = (res is Map && res['message'] != null)
          ? res['message'].toString()
          : 'تم إرسال الرمز إلى بريدك الإلكتروني';
      _showMsg(msg);
      if (mounted) setState(() => _codeSent = true);
    } catch (e) {
      _showMsg(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final res = await _api.post(
        url: '$baseUrl/reset-password',
        body: {
          'email': _emailController.text.trim(),
          'otp': _otpController.text.trim(),
          'password': _passwordController.text,
          'password_confirmation': _confirmController.text,
        },
      );
      final msg = (res is Map && res['message'] != null)
          ? res['message'].toString()
          : 'تم تغيير كلمة المرور بنجاح';
      _showMsg(msg);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showMsg(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _primaryTeal,
        foregroundColor: Colors.white,
        title: Text(isAr ? 'استعادة كلمة المرور' : 'Reset Password'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Icon(Icons.lock_reset_rounded, size: 70, color: _primaryTeal),
              const SizedBox(height: 16),
              Text(
                _codeSent
                    ? (isAr
                        ? 'أدخل الرمز المرسل لبريدك وكلمة المرور الجديدة'
                        : 'Enter the code sent to your email and your new password')
                    : (isAr
                        ? 'أدخل بريدك الإلكتروني لإرسال رمز التحقق'
                        : 'Enter your email to receive a reset code'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _emailController,
                enabled: !_loading && !_codeSent,
                keyboardType: TextInputType.emailAddress,
                textDirection: ui.TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: isAr ? 'البريد الإلكتروني' : 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty || !v.contains('@')) {
                    return isAr ? 'أدخل بريداً إلكترونياً صحيحاً' : 'Enter a valid email';
                  }
                  return null;
                },
              ),
              if (_codeSent) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _otpController,
                  enabled: !_loading,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textDirection: ui.TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: isAr ? 'رمز التحقق (6 أرقام)' : 'OTP Code (6 digits)',
                    prefixIcon: const Icon(Icons.pin_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => (v == null || v.trim().length != 6)
                      ? (isAr ? 'أدخل الرمز المكوّن من 6 أرقام' : 'Enter the 6-digit code')
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  enabled: !_loading,
                  obscureText: _obscure,
                  textDirection: ui.TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: isAr ? 'كلمة المرور الجديدة' : 'New Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.length < 6) return 'password_min'.tr();
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmController,
                  enabled: !_loading,
                  obscureText: _obscure,
                  textDirection: ui.TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: 'confirm_password'.tr(),
                    prefixIcon: const Icon(Icons.lock_reset_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    if (v != _passwordController.text) return 'passwords_not_match'.tr();
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : (_codeSent ? _resetPassword : _sendCode),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryTeal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : Text(
                          _codeSent
                              ? (isAr ? 'تغيير كلمة المرور' : 'Reset Password')
                              : (isAr ? 'إرسال رمز التحقق' : 'Send Code'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}