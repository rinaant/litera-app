import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';
import '../models/models.dart';

class AuthService {
  static const _access = 'accessToken';
  static const _refresh = 'refreshToken';
  static const _userKey = 'user';

  Future<void> saveTokens(String access, String refresh) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_access, access);
    await p.setString(_refresh, refresh);
  }

  Future<String?> getAccessToken() async =>
      (await SharedPreferences.getInstance()).getString(_access);

  Future<String?> getRefreshToken() async =>
      (await SharedPreferences.getInstance()).getString(_refresh);

  Future<void> saveUser(UserModel user) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getSavedUser() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_userKey);
    if (s == null) return null;
    return UserModel.fromJson(jsonDecode(s));
  }

  Future<void> clearAll() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_access);
    await p.remove(_refresh);
    await p.remove(_userKey);
  }

  Future<bool> isLoggedIn() async {
    final t = await getAccessToken();
    return t != null && t.isNotEmpty;
  }

  Future<Map<String, String>> authHeaders() async {
    final t = await getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('${K.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final j = jsonDecode(res.body);
      if (res.statusCode == 200 && j['success'] == true) {
        final d = j['data'];
        await saveTokens(d['accessToken'], d['refreshToken']);
        final user = UserModel.fromJson(d['user']);
        await saveUser(user);
        return {'success': true, 'user': user};
      }
      return {'success': false, 'message': j['message'] ?? 'Login gagal'};
    } catch (_) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('${K.baseUrl}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      final j = jsonDecode(res.body);
      if ((res.statusCode == 200 || res.statusCode == 201) && j['success'] == true) {
        final d = j['data'];
        await saveTokens(d['accessToken'], d['refreshToken']);
        final user = UserModel.fromJson(d['user']);
        await saveUser(user);
        return {'success': true, 'user': user};
      }
      return {'success': false, 'message': j['message'] ?? 'Registrasi gagal'};
    } catch (_) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<bool> refreshToken() async {
    try {
      final rt = await getRefreshToken();
      if (rt == null) return false;
      final res = await http.post(
        Uri.parse('${K.baseUrl}/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': rt}),
      );
      final j = jsonDecode(res.body);
      if (res.statusCode == 200 && j['success'] == true) {
        await saveTokens(j['data']['accessToken'], j['data']['refreshToken']);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final headers = await authHeaders();
      final res = await http.get(Uri.parse('${K.baseUrl}/auth/profile'), headers: headers);
      final j = jsonDecode(res.body);
      if (res.statusCode == 200 && j['success'] == true) {
        final user = UserModel.fromJson(j['data']['user']);
        await saveUser(user);
        return {'success': true, 'user': user};
      }
      return {'success': false, 'message': j['message']};
    } catch (_) {
      return {'success': false, 'message': 'Gagal memuat profil'};
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final headers = await authHeaders();
      final res = await http.put(
        Uri.parse('${K.baseUrl}/auth/profile'),
        headers: headers,
        body: jsonEncode(data),
      );
      final j = jsonDecode(res.body);
      if (res.statusCode == 200 && j['success'] == true) {
        final user = UserModel.fromJson(j['data']['user']);
        await saveUser(user);
        return {'success': true, 'user': user};
      }
      return {'success': false, 'message': j['message']};
    } catch (_) {
      return {'success': false, 'message': 'Gagal memperbarui profil'};
    }
  }

  Future<void> logout() async {
    try {
      final headers = await authHeaders();
      final rt = await getRefreshToken();
      await http.post(
        Uri.parse('${K.baseUrl}/auth/logout'),
        headers: headers,
        body: jsonEncode({'refreshToken': rt}),
      );
    } catch (_) {}
    await clearAll();
  }
}
