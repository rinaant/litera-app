import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/services.dart';

enum ViewState { initial, loading, success, error }
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

// ─── Auth Provider ──────────────────────────────────────────────────────────
class AuthProvider extends ChangeNotifier {
  final _svc = AuthService();
  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _error;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get error => _error;
  bool get isAuth => _status == AuthStatus.authenticated;

  Future<void> checkAuth() async {
    _status = AuthStatus.loading;
    notifyListeners();
    if (await _svc.isLoggedIn()) {
      _user = await _svc.getSavedUser();
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();
    final r = await _svc.login(email, password);
    if (r['success'] == true) {
      _user = r['user'];
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }
    _error = r['message'];
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();
    final r = await _svc.register(name, email, password);
    if (r['success'] == true) {
      _user = r['user'];
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }
    _error = r['message'];
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> updateProfile(String name) async {
    final r = await _svc.updateProfile({'name': name});
    if (r['success'] == true) {
      _user = r['user'];
      notifyListeners();
      return true;
    }
    _error = r['message'];
    notifyListeners();
    return false;
  }

  Future<void> refreshProfile() async {
    final r = await _svc.getProfile();
    if (r['success'] == true) {
      _user = r['user'];
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _svc.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    if (_status == AuthStatus.error) _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}

// ─── Task Provider ──────────────────────────────────────────────────────────
class TaskProvider extends ChangeNotifier {
  final _svc = TaskService();
  ViewState _state = ViewState.initial;
  List<TaskModel> _tasks = [];
  TaskStats _stats = TaskStats.empty();
  String? _error;
  String _search = '';
  String _filterStatus = '';
  String _filterPriority = '';

  ViewState get state => _state;
  List<TaskModel> get tasks => _tasks;
  TaskStats get stats => _stats;
  String? get error => _error;
  String get filterStatus => _filterStatus;
  String get filterPriority => _filterPriority;

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _state = ViewState.loading;
      notifyListeners();
    }
    final r = await _svc.getTasks(
      status: _filterStatus.isEmpty ? null : _filterStatus,
      priority: _filterPriority.isEmpty ? null : _filterPriority,
      search: _search.isEmpty ? null : _search,
    );
    if (r['success'] == true) {
      _tasks = r['tasks'];
      _stats = r['stats'];
      _state = ViewState.success;
      _error = null;
    } else {
      _error = r['message'];
      _state = ViewState.error;
    }
    notifyListeners();
  }

  void setSearch(String q) { _search = q; load(); }
  void setFilter({String? status, String? priority}) {
    if (status != null) _filterStatus = status;
    if (priority != null) _filterPriority = priority;
    load();
  }
  void clearFilters() { _search = ''; _filterStatus = ''; _filterPriority = ''; load(); }

  Future<bool> create(Map<String, dynamic> data) async {
    final r = await _svc.createTask(data);
    if (r['success'] == true) { await load(silent: true); return true; }
    _error = r['message']; notifyListeners(); return false;
  }

  Future<bool> update(String id, Map<String, dynamic> data) async {
    final r = await _svc.updateTask(id, data);
    if (r['success'] == true) { await load(silent: true); return true; }
    _error = r['message']; notifyListeners(); return false;
  }

  Future<bool> delete(String id) async {
    final r = await _svc.deleteTask(id);
    if (r['success'] == true) {
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
      await load(silent: true);
      return true;
    }
    _error = r['message']; notifyListeners(); return false;
  }
}

// ─── Project Provider ────────────────────────────────────────────────────────
class ProjectProvider extends ChangeNotifier {
  final _svc = ProjectService();
  ViewState _state = ViewState.initial;
  List<ProjectModel> _projects = [];
  String? _error;
  String _search = '';

  ViewState get state => _state;
  List<ProjectModel> get projects => _projects;
  String? get error => _error;

  Future<void> load({bool silent = false}) async {
    if (!silent) { _state = ViewState.loading; notifyListeners(); }
    final r = await _svc.getProjects(search: _search.isEmpty ? null : _search);
    if (r['success'] == true) {
      _projects = r['projects'];
      _state = ViewState.success;
      _error = null;
    } else {
      _error = r['message'];
      _state = ViewState.error;
    }
    notifyListeners();
  }

  void setSearch(String q) { _search = q; load(); }

  Future<bool> create(Map<String, dynamic> data) async {
    final r = await _svc.createProject(data);
    if (r['success'] == true) { await load(silent: true); return true; }
    _error = r['message']; notifyListeners(); return false;
  }

  Future<bool> update(String id, Map<String, dynamic> data) async {
    final r = await _svc.updateProject(id, data);
    if (r['success'] == true) { await load(silent: true); return true; }
    _error = r['message']; notifyListeners(); return false;
  }

  Future<bool> delete(String id) async {
    final r = await _svc.deleteProject(id);
    if (r['success'] == true) {
      _projects.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    }
    _error = r['message']; notifyListeners(); return false;
  }
}
