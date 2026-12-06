import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/api_constants.dart';

class ApplicationHistoryService {
  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  Future<List<Map<String, dynamic>>> getMyApplications() async {
    final userId = await _currentUserId();
    final response = await http
        .get(
          Uri.parse('${ApiConstants.ungTuyen}/history/ung-vien/$userId'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        _extractError(response, 'Không tải được lịch sử ứng tuyển'),
      );
    }

    return _decodeList(response.body);
  }

  Future<List<Map<String, dynamic>>> getApplicationsByCv(int idCv) async {
    if (idCv <= 0) return [];

    final response = await http
        .get(
          Uri.parse('${ApiConstants.ungTuyen}/history/cv/$idCv'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 404) return [];

    if (response.statusCode != 200) {
      throw Exception(
        _extractError(response, 'Không tải được lịch sử ứng tuyển'),
      );
    }

    return _decodeList(response.body);
  }

  Future<Map<String, dynamic>?> getLatestCv() async {
    final userId = await _currentUserId();
    final response = await http
        .get(
          Uri.parse('${ApiConstants.hoSoCv}/latest-by-taikhoan/$userId'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 404) return null;

    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Không tải được CV mới nhất'));
    }

    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<Map<String, dynamic>> updateMyExperience(String kinhNghiem) async {
    final userId = await _currentUserId();
    final response = await http
        .put(
          Uri.parse('${ApiConstants.hoSoCv}/kinh-nghiem-by-taikhoan/$userId'),
          headers: _headers,
          body: jsonEncode({'kinhNghiem': kinhNghiem}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        _extractError(response, 'Không cập nhật được kinh nghiệm'),
      );
    }

    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<int> _currentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId') ?? 0;
    if (userId == 0) {
      throw Exception('Không tìm thấy tài khoản đang đăng nhập');
    }
    return userId;
  }

  List<Map<String, dynamic>> _decodeList(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _extractError(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        final message = decoded['message']?.toString();
        if (message != null && message.trim().isNotEmpty) return message;
      }
    } catch (_) {}

    return '$fallback (${response.statusCode})';
  }
}
