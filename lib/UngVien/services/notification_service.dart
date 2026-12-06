import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utils/api_constants.dart';

class AppNotificationService {
  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  Future<List<Map<String, dynamic>>> getUngVienNotifications(int userId) async {
    return _getNotifications(
      '${ApiConstants.ungTuyen}/notifications/ung-vien/$userId',
    );
  }

  Future<List<Map<String, dynamic>>> getNtdNotifications(int userId) async {
    return _getNotifications(
      '${ApiConstants.ungTuyen}/notifications/ntd/$userId',
    );
  }

  Future<List<Map<String, dynamic>>> _getNotifications(String url) async {
    final response = await http
        .get(Uri.parse(url), headers: _headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi tải thông báo: ${response.statusCode} | ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list = decoded is List ? decoded : [];
    return list.cast<Map<String, dynamic>>();
  }
}
