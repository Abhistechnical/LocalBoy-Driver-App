import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final response = await _api.post('/auth/send-otp', data: {
      'phone': phone,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> verifyOtp(
    String phone,
    String otp, {
    String? name,
    String? email,
  }) async {
    final data = <String, dynamic>{
      'phone': phone,
      'otp': otp,
      'role': 'driver',
    };
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;

    final response = await _api.post('/auth/verify-otp', data: data);

    final token = response.data['token'];
    final userData = response.data['user'];

    await _storage.saveToken(token);
    await _storage.saveUser(User.fromJson(userData));

    return response.data;
  }

  Future<User?> getCurrentUser() async {
    return await _storage.getUser();
  }

  Future<void> logout() async {
    await _storage.clearAll();
  }

  Future<bool> isLoggedIn() async {
    return await _storage.isLoggedIn();
  }
}
