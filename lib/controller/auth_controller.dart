import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // 🔹 Cek apakah email ada di tabel users
      final emailCheck = await _client
          .from('users')
          .select('id, Role')
          .eq('Email', email)
          .maybeSingle();

      if (emailCheck == null) {
        // Email tidak terdaftar
        return {'success': false, 'message': 'email_salah'};
      }

      // 🔹 Email ada, coba login
      final AuthResponse response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null || response.session == null) {
        // Password salah
        return {'success': false, 'message': 'password_salah'};
      }

      final role = emailCheck['Role'] ?? 'petugas';

      // 🔹 Simpan session & role
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('authToken', response.session!.accessToken);
      await prefs.setString('role', role);

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': response.user,
        'role': role,
      };
    } on AuthException catch (e) {
      // Tangani error Supabase standar
      if (e.message.contains('Invalid login credentials')) {
        return {'success': false, 'message': 'password_salah'};
      } else if (e.message.contains('User not found')) {
        return {'success': false, 'message': 'email_salah'};
      } else {
        return {'success': false, 'message': e.message};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e'
      };
    }
  }

  // ================= ROLE =================
  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  bool isAdmin(String role) => role.toLowerCase() == 'admin';
  bool isPetugas(String role) => role.toLowerCase() == 'petugas';

  // ================= AUTH =================
  User? getCurrentUser() => _client.auth.currentUser;
  Session? getCurrentSession() => _client.auth.currentSession;

  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await _client.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
