import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';
import '../../services/auth_storage.dart';
import '../../services/fcm_service.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());

  final Api _api = Api();

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String location,
  }) async {
    emit(RegisterLoading());
    try {
      final fcmToken = await FcmService.getToken();

      final response = await _api.post(
        url: '$baseUrl/register',
        body: {
          'name': name.trim(),
          'phone': phone.trim(),
          'email': email.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
          'location': location.trim(),
          if (fcmToken != null) 'fcm_token': fcmToken,
        },
      );

      final Map<String, dynamic> data = response is Map<String, dynamic>
          ? response
          : <String, dynamic>{};

      if (data['status'] == false) {
        emit(
          RegisterFailure(data['message']?.toString() ?? 'فشل إنشاء الحساب'),
        );
        return;
      }

      if (data['requires_verification'] == true) {
        emit(
          RegisterOtpRequired(
            email: data['email']?.toString() ?? email.trim(),
            message:
                data['message']?.toString() ??
                'تم إرسال رمز التحقق إلى بريدك الإلكتروني',
          ),
        );
        return;
      }

      final String token = data['token']?.toString() ?? '';
      final Map<String, dynamic> user = data['user'] is Map<String, dynamic>
          ? data['user'] as Map<String, dynamic>
          : <String, dynamic>{};

      final String role = user['role']?.toString() ?? 'user';

      if (token.isNotEmpty) {
        await AuthStorage.saveSession(token: token, role: role);
      }

      emit(
        RegisterSuccess(
          role: role,
          message: data['message']?.toString() ?? 'تم إنشاء الحساب بنجاح',
        ),
      );
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      emit(RegisterFailure(errorText));
    }
  }
}