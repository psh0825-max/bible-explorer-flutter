import 'package:flutter/material.dart';
import '../services/local_storage.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _session;
  bool _loading = false;
  String? _error;

  Map<String, dynamic>? get session => _session;
  bool get isLoggedIn => _session != null;
  bool get loading => _loading;
  String? get error => _error;
  String get userId => _session?['id'] ?? '';
  String get userName => _session?['name'] ?? '';
  String get classId => _session?['classId'] ?? '';

  Future<void> loadSession() async {
    await LocalStorage.init();
    _session = LocalStorage.getSession();
    notifyListeners();
  }

  Future<bool> login(String classCode, String name, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.login(classCode, name, password);
      if (data['success'] == true && data['user'] != null) {
        _session = Map<String, dynamic>.from(data['user']);
        _session!['classCode'] = classCode;
        await LocalStorage.setSession(_session!);
        _loading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['error'] ?? '로그인 실패';
        _loading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = '서버 연결에 실패했습니다';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String classCode, String name, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.register(classCode, name, password);
      if (data['success'] == true && data['user'] != null) {
        _session = Map<String, dynamic>.from(data['user']);
        _session!['classCode'] = classCode;
        await LocalStorage.setSession(_session!);
        _loading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['error'] ?? '회원가입 실패';
        _loading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = '서버 연결에 실패했습니다';
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _session = null;
    await LocalStorage.clearSession();
    notifyListeners();
  }
}
