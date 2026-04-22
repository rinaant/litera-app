import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/theme.dart';
import '../models/models.dart';
import 'auth_service.dart';

class ApiService {
  final AuthService _auth = AuthService();

  Future<Map<String, dynamic>> _req(String method, String endpoint,
      {Map<String, dynamic>? body, bool retry = true}) async {
    try {
      final headers = await _auth.authHeaders();
      final uri = Uri.parse('${K.baseUrl}$endpoint');
      http.Response res;

      switch (method) {
        case 'GET':   res = await http.get(uri, headers: headers); break;
        case 'POST':  res = await http.post(uri, headers: headers, body: jsonEncode(body)); break;
        case 'PUT':   res = await http.put(uri, headers: headers, body: jsonEncode(body)); break;
        case 'DELETE': res = await http.delete(uri, headers: headers); break;
        default: return {'success': false, 'message': 'Invalid method'};
      }

      final j = jsonDecode(res.body);
      if (res.statusCode == 401 && j['code'] == 'TOKEN_EXPIRED' && retry) {
        final ok = await _auth.refreshToken();
        if (ok) return _req(method, endpoint, body: body, retry: false);
        return {'success': false, 'message': 'Sesi habis, silakan login ulang', 'unauthorized': true};
      }
      return {'success': j['success'] ?? false, ...j};
    } catch (_) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server. Pastikan backend berjalan.'};
    }
  }

  Future<Map<String, dynamic>> get(String ep) => _req('GET', ep);
  Future<Map<String, dynamic>> post(String ep, Map<String, dynamic> b) => _req('POST', ep, body: b);
  Future<Map<String, dynamic>> put(String ep, Map<String, dynamic> b) => _req('PUT', ep, body: b);
  Future<Map<String, dynamic>> delete(String ep) => _req('DELETE', ep);
}

class TaskService {
  final _api = ApiService();

  Future<Map<String, dynamic>> getTasks({String? status, String? priority, String? search}) async {
    String ep = '/tasks?';
    if (status != null && status.isNotEmpty) ep += 'status=$status&';
    if (priority != null && priority.isNotEmpty) ep += 'priority=$priority&';
    if (search != null && search.isNotEmpty) ep += 'search=${Uri.encodeComponent(search)}&';

    final res = await _api.get(ep);
    if (res['success'] == true) {
      final d = res['data'];
      return {
        'success': true,
        'tasks': (d['tasks'] as List).map((t) => TaskModel.fromJson(t)).toList(),
        'stats': TaskStats.fromJson(d['stats'] ?? {}),
      };
    }
    return {'success': false, 'message': res['message'] ?? 'Gagal memuat tugas'};
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> data) async {
    final res = await _api.post('/tasks', data);
    if (res['success'] == true) return {'success': true, 'task': TaskModel.fromJson(res['data']['task'])};
    return {'success': false, 'message': res['message'] ?? 'Gagal membuat tugas'};
  }

  Future<Map<String, dynamic>> updateTask(String id, Map<String, dynamic> data) async {
    final res = await _api.put('/tasks/$id', data);
    if (res['success'] == true) return {'success': true, 'task': TaskModel.fromJson(res['data']['task'])};
    return {'success': false, 'message': res['message'] ?? 'Gagal mengubah tugas'};
  }

  Future<Map<String, dynamic>> deleteTask(String id) async {
    final res = await _api.delete('/tasks/$id');
    return {'success': res['success'] == true, 'message': res['message']};
  }
}

class ProjectService {
  final _api = ApiService();

  Future<Map<String, dynamic>> getProjects({String? search}) async {
    String ep = '/projects?';
    if (search != null && search.isNotEmpty) ep += 'search=${Uri.encodeComponent(search)}&';
    final res = await _api.get(ep);
    if (res['success'] == true) {
      return {
        'success': true,
        'projects': (res['data']['projects'] as List).map((p) => ProjectModel.fromJson(p)).toList(),
      };
    }
    return {'success': false, 'message': res['message'] ?? 'Gagal memuat proyek'};
  }

  Future<Map<String, dynamic>> createProject(Map<String, dynamic> data) async {
    final res = await _api.post('/projects', data);
    if (res['success'] == true) return {'success': true, 'project': ProjectModel.fromJson(res['data']['project'])};
    return {'success': false, 'message': res['message'] ?? 'Gagal membuat proyek'};
  }

  Future<Map<String, dynamic>> updateProject(String id, Map<String, dynamic> data) async {
    final res = await _api.put('/projects/$id', data);
    if (res['success'] == true) return {'success': true, 'project': ProjectModel.fromJson(res['data']['project'])};
    return {'success': false, 'message': res['message'] ?? 'Gagal mengubah proyek'};
  }

  Future<Map<String, dynamic>> deleteProject(String id) async {
    final res = await _api.delete('/projects/$id');
    return {'success': res['success'] == true, 'message': res['message']};
  }
}
