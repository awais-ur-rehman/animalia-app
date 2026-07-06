import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';

class AuthRepository {
  final ApiClient _client;
  final SecureStorage _storage;

  AuthRepository(this._client, this._storage);

  Future<void> signup(String email, String password) async {
    await _client.dio.post('/auth/signup', data: {'email': email, 'password': password});
  }

  Future<void> verifyOtp(String email, String code) async {
    final res = await _client.dio.post('/auth/verify-otp', data: {'email': email, 'code': code});
    await _storage.saveTokens(
      access: res.data['accessToken'] as String,
      refresh: res.data['refreshToken'] as String,
    );
  }

  Future<void> resendOtp(String email) async {
    await _client.dio.post('/auth/resend-otp', data: {'email': email});
  }

  Future<void> login(String email, String password) async {
    final res = await _client.dio.post('/auth/login', data: {'email': email, 'password': password});
    await _storage.saveTokens(
      access: res.data['accessToken'] as String,
      refresh: res.data['refreshToken'] as String,
    );
  }

  Future<void> forgotPassword(String email) async {
    await _client.dio.post('/auth/forgot-password', data: {'email': email});
  }

  Future<void> resetPassword(String email, String code, String newPassword) async {
    await _client.dio.post('/auth/reset-password', data: {
      'email': email,
      'code': code,
      'newPassword': newPassword,
    });
  }

  Future<void> logout() => _storage.clear();

  Future<void> deleteAccount() async {
    await _client.dio.delete('/auth/me');
    await _storage.clear();
  }

  String _humanError(DioException e) {
    final status = e.response?.statusCode;
    final msg = e.response?.data?['error'] as String?;
    if (status == 401 || status == 403) return 'Wrong email or password.';
    if (status == 409) return 'An account with this email already exists.';
    if (status == 429) return 'Too many attempts. Please wait a moment.';
    if (status == 400 && msg?.contains('verified') == true) return 'Please verify your email first.';
    if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your internet.';
    }
    if (e.type == DioExceptionType.connectionError) return 'No internet connection.';
    return 'Something went wrong. Please try again.';
  }

  String toHumanError(Object e) => e is DioException ? _humanError(e) : 'Something went wrong.';
}
