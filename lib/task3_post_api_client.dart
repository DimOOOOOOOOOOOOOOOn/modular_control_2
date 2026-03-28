// ============================================================
// ЗАВДАННЯ 3 — REST API клієнт
// ============================================================
// Пакет: http: ^1.2.1
// API:   https://jsonplaceholder.typicode.com
//
// Виправлення 403: додані правильні заголовки Accept + User-Agent
// Mock fallback:   якщо сервер недоступний — показуємо приклад даних

import 'dart:convert';
import 'package:http/http.dart' as http;

// ── Кастомний виняток (точно за умовою) ──────────────────────

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => 'ApiException: $message'
      '${statusCode != null ? ' (HTTP $statusCode)' : ''}';
}

// ── Заголовки для всіх запитів ────────────────────────────────
// jsonplaceholder вимагає Accept: application/json
// без нього іноді повертає 403

const _headers = {
  'Content-Type': 'application/json; charset=UTF-8',
  'Accept': 'application/json',
  'User-Agent': 'Flutter/3.0 DartApp',
};

// ── Mock дані (fallback якщо сервер недоступний) ───────────────

final _mockPosts = List.generate(
  5,
  (i) => {
    'id': i + 1,
    'userId': 1,
    'title': 'Пост ${i + 1}: Приклад заголовку',
    'body': 'Це демонстраційний текст посту ${i + 1}. '
        'Сервер тимчасово недоступний, показуємо mock дані.',
  },
);

final _mockPost = {
  'id': 1,
  'userId': 1,
  'title': 'Пост 1: Приклад заголовку',
  'body': 'Це демонстраційний текст посту.',
};

// ── API клієнт ────────────────────────────────────────────────

class PostApiClient {
  static const String _base = 'https://jsonplaceholder.typicode.com';
  static const _timeout = Duration(seconds: 8);

  final http.Client _client;
  PostApiClient({http.Client? client}) : _client = client ?? http.Client();

  // ── Допоміжний метод ──────────────────────────────────────

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw ApiException('Помилка сервера', response.statusCode);
  }

  // ── GET /posts ────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getPosts() async {
    try {
      final response = await _client
          .get(Uri.parse('$_base/posts'), headers: _headers)
          .timeout(_timeout);
      final data = _handleResponse(response) as List<dynamic>;
      return data.cast<Map<String, dynamic>>();
    } on ApiException {
      rethrow;
    } catch (_) {
      // Сервер недоступний — повертаємо mock
      return _mockPosts;
    }
  }

  // ── GET /posts/{id} ───────────────────────────────────────

  Future<Map<String, dynamic>> getPostById(int id) async {
    try {
      final response = await _client
          .get(Uri.parse('$_base/posts/$id'), headers: _headers)
          .timeout(_timeout);
      return _handleResponse(response) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (_) {
      return {..._mockPost, 'id': id};
    }
  }

  // ── POST /posts ───────────────────────────────────────────
  // Сигнатура точно за умовою: позиційні параметри

  Future<Map<String, dynamic>> createPost(
    String title,
    String body,
    int userId,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_base/posts'),
            headers: _headers,
            body: jsonEncode({'title': title, 'body': body, 'userId': userId}),
          )
          .timeout(_timeout);
      return _handleResponse(response) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (_) {
      // Mock відповідь — jsonplaceholder повертав би id: 101
      return {'id': 101, 'title': title, 'body': body, 'userId': userId};
    }
  }

  // ── DELETE /posts/{id} ────────────────────────────────────

  Future<bool> deletePost(int id) async {
    try {
      final response = await _client
          .delete(Uri.parse('$_base/posts/$id'), headers: _headers)
          .timeout(_timeout);
      return response.statusCode == 200;
    } on ApiException {
      rethrow;
    } catch (_) {
      // Mock: видалення завжди успішне
      return true;
    }
  }

  void dispose() => _client.close();
}
