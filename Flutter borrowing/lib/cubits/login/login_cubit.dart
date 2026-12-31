import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constants.dart';
import '../../services/api.dart';
import '../../services/auth_storage.dart';
import '../../services/fcm_service.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  final Api _api = Api();

  Future<void> login({required String phone, required String password}) async {
    emit(LoginLoading());
    try {
      final fcmToken = await FcmService.getToken();

      final response = await _api.post(
        url: '$baseUrl/login',
        body: {
          'phone': phone.trim(),
          'password': password,
          if (fcmToken != null) 'fcm_token': fcmToken,
        },
      );

      final Map<String, dynamic> data = response is Map<String, dynamic>
          ? response
          : <String, dynamic>{};

      if (data['status'] == false) {
        emit(LoginFailure(data['message']?.toString() ?? 'فشل تسجيل الدخول'));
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
        LoginSuccess(
          role: role,
          message: data['message']?.toString() ?? 'تم تسجيل الدخول بنجاح',
        ),
      );
    } catch (e) {
      final errorText = e.toString().replaceFirst('Exception: ', '');
      emit(LoginFailure(errorText));
    }
  }
}