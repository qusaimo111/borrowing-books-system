import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/api.dart';
import '../services/auth_storage.dart';
import '../services/fcm_service.dart';
import 'admin_screen.dart';
import 'main_shell_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;

  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const Color _primaryTeal = Color(0xFF00A8B5);

  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _api = Api();

  bool _loading = false;
  bool _resending = false;

  @override
  void dispose() {
    _otpController.dispose();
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

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final fcmToken = await FcmService.getToken();

      final res = await _api.post(
        url: '$baseUrl/verify-otp',
        body: {
          'email': widget.email.trim(),
          'otp': _otpController.text.trim(),
          if (fcmToken != null) 'fcm_token': fcmToken,
        },
      );

      final data = res is Map<String, dynamic> ? res : <String, dynamic>{};
      if (data['status'] == false) {
        _showMsg(data['message']?.toString() ?? 'رمز التحقق غير صحيح', isError: true);
        return;
      }

      final token = data['token']?.toString() ?? '';
      final user = data['user'] is Map ? Map<String, dynamic>.from(data['user']) : {};
      final role = user['role']?.toString() ?? 'user';

      if (token.isNotEmpty) {
        await AuthStorage.saveSession(token: token, role: role);
      }

      _showMsg(data['message']?.toString() ?? 'تم تفعيل الحساب بنجاح');

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => role == 'admin'
              ? const AdminScreen()
              : MainShellScreen(role: role),
        ),
        (_) => false,
      );
    } catch (e) {
      _showMsg(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      final res = await _api.post(
        url: '$baseUrl/resend-otp',
        body: {'email': widget.email.trim()},
      );
      final msg = (res is Map && res['message'] != null)
          ? res['message'].toString()
          : 'تم إعادة إرسال الرمز';
      _showMsg(msg);
    } catch (e) {
      _showMsg(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _primaryTeal,
        foregroundColor: Colors.white,
        title: Text(isAr ? 'التحقق من البريد الإلكتروني' : 'Email Verification'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Icon(Icons.mark_email_read_outlined, size: 72, color: _primaryTeal),
              const SizedBox(height: 16),
              Text(
                isAr
                    ? 'أدخل رمز التحقق المكوّن من 6 أرقام المرسل إلى:\n${widget.email}'
                    : 'Enter the 6-digit verification code sent to:\n${widget.email}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _otpController,
                enabled: !_loading,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                textDirection: ui.TextDirection.ltr,
                style: const TextStyle(fontSize: 22, letterSpacing: 8, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: isAr ? 'رمز التحقق (OTP)' : 'Verification Code (OTP)',
                  hintText: '123456',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) {
                  if (v == null || v.trim().length != 6) {
                    return isAr ? 'أدخل الرمز المكوّن من 6 أرقام' : 'Enter the 6-digit code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _verify,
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
                          isAr ? 'تأكيد وتفعيل الحساب' : 'Verify Account',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: (_loading || _resending) ? null : _resend,
                child: Text(
                  _resending
                      ? (isAr ? 'جاري الإرسال...' : 'Sending...')
                      : (isAr ? 'إعادة إرسال الرمز' : 'Resend Code'),
                  style: const TextStyle(color: _primaryTeal, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}