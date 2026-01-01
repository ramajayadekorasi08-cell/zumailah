import 'local_storage_service.dart';

class AuthService {
  /// ================= LOGIN =================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500)); // Simulasi delay

      final admin = await LocalStorageService.getAdmin();

      if (admin != null &&
          admin['email'] == email &&
          admin['password'] == password) {
        // Generate token
        final token = 'token_${DateTime.now().millisecondsSinceEpoch}';
        await LocalStorageService.saveToken(token);

        return {
          'success': true,
          'message': 'Login berhasil',
          'data': {
            'token': token,
            'user': {
              'id': admin['id'],
              'name': admin['name'],
              'email': admin['email'],
            },
          },
        };
      }

      return {
        'success': false,
        'message': 'Email atau password salah',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  /// ================= TOKEN =================
  static Future<String?> getToken() async {
    return await LocalStorageService.getToken();
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// ================= LOGOUT =================
  Future<Map<String, dynamic>> logout() async {
    try {
      await LocalStorageService.removeToken();

      return {
        'success': true,
        'message': 'Logout berhasil',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal logout: ${e.toString()}',
      };
    }
  }
}