import 'package:dio/dio.dart';
import '../config/constants.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ));

  // Auth
  static Future<Map<String, dynamic>> login(String classCode, String name, String password) async {
    final res = await _dio.post('/api/auth/login', data: {
      'classCode': classCode,
      'name': name,
      'password': password,
    });
    return res.data;
  }

  static Future<Map<String, dynamic>> register(String classCode, String name, String password) async {
    final res = await _dio.post('/api/auth/login', data: {
      'classCode': classCode,
      'name': name,
      'password': password,
      'isNewStudent': true,
    });
    return res.data;
  }

  // AI Chat
  static Future<String> chatWithAI(String message, {String? context}) async {
    final res = await _dio.post('/api/chat', data: {
      'message': message,
      if (context != null) 'context': context,
    });
    return res.data['reply'] ?? res.data['response'] ?? '';
  }

  // Quiz
  static Future<Map<String, dynamic>> generateQuiz(String bookNum, int chapter) async {
    final res = await _dio.post('/api/generate-quiz', data: {
      'book': bookNum,
      'chapter': chapter,
    });
    return res.data;
  }

  // Reading
  static Future<void> recordReading(String userId, String book, int chapter) async {
    await _dio.post('/api/reading', data: {
      'userId': userId,
      'book': book,
      'chapter': chapter,
    });
  }

  // Points / Leaderboard
  static Future<List<dynamic>> getLeaderboard(String classId) async {
    final res = await _dio.get('/api/points/leaderboard', queryParameters: {'classId': classId});
    return res.data is List ? res.data : (res.data['leaderboard'] ?? []);
  }

  // Student Cards
  static Future<List<dynamic>> getCards(String userId) async {
    final res = await _dio.get('/api/student/cards', queryParameters: {'userId': userId});
    return res.data is List ? res.data : (res.data['cards'] ?? []);
  }

  // Points
  static Future<void> addPoints(String userId, int amount, String reason) async {
    await _dio.post('/api/points', data: {
      'userId': userId,
      'amount': amount,
      'reason': reason,
    });
  }
}
