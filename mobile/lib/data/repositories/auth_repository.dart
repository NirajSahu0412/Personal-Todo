import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/token_storage.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  Future<bool> hasToken() async => (await _tokens.read()) != null;

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) => _authenticate('/auth/register', {
    'name': name,
    'email': email,
    'password': password,
  });

  Future<AppUser> login({required String email, required String password}) =>
      _authenticate('/auth/login', {'email': email, 'password': password});

  Future<AppUser> fetchProfile() async {
    try {
      final res = await _api.dio.get('/profile');
      return AppUser.fromJson(res.data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<AppUser> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final res = await _api.dio.put(
        '/profile',
        data: {'name': name, 'phone': phone},
      );
      return AppUser.fromJson(res.data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final res = await _api.dio.put(
        '/profile/password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      // Changing the password invalidates old tokens; the server returns a fresh one.
      await _tokens.save(res.data['token'] as String);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// Logging out removes the token from the device.
  Future<void> logout() => _tokens.clear();

  Future<AppUser> _authenticate(String path, Map<String, dynamic> body) async {
    try {
      final res = await _api.dio.post(path, data: body);
      await _tokens.save(res.data['token'] as String);
      return AppUser.fromJson(res.data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
