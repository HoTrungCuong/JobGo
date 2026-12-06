import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../UngVien/utils/api_constants.dart';

class InvitationException implements Exception {
  InvitationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class InvitationService {
  static const String _notificationsKey = 'ntd_notifications';
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  static Future<List<Map<String, dynamic>>> getRecruiterJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId') ?? 0;

    if (userId == 0) {
      throw InvitationException('Không tìm thấy userId nhà tuyển dụng');
    }

    final response = await http
        .get(
          Uri.parse('${ApiConstants.tinTuyenDung}/by-taikhoan/$userId'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw InvitationException(
        _errorMessage('Không tải được tin tuyển dụng', response),
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list = decoded is List ? decoded : [];
    return list.cast<Map<String, dynamic>>().where((job) {
      final status = job['trangThai']?.toString().trim() ?? '';
      return status != 'Đã đóng' && status != 'Ngừng tuyển';
    }).toList();
  }

  static Future<Map<String, dynamic>> sendInvitation({
    required int idCv,
    required int idTin,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConstants.ungTuyen}/invite'),
          headers: _headers,
          body: jsonEncode({'idCv': idCv, 'idTin': idTin}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw InvitationException(
        _errorMessage('Không gửi được lời mời', response),
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final status = data['trangThai']?.toString().trim() ?? '';
    if (status != 'Chờ phản hồi') {
      throw InvitationException(
        data['message']?.toString() ??
            'Lời mời chưa được tạo vì CV đang ở trạng thái $status',
      );
    }

    return data;
  }

  static Future<List<Map<String, dynamic>>> getUvInvitations({
    int? userId,
  }) async {
    final resolvedUserId = userId ?? await _getCurrentUserId();

    if (resolvedUserId == 0) {
      throw InvitationException('Không tìm thấy tài khoản ứng viên');
    }

    final response = await http
        .get(
          Uri.parse(
            '${ApiConstants.ungTuyen}/invitations/ung-vien/$resolvedUserId',
          ),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw InvitationException(
        _errorMessage('Không tải được lời mời', response),
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list = decoded is List ? decoded : [];
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> uvRespondToInvitation({
    required int idUngTuyen,
    required String response,
  }) async {
    final apiResponse = await http
        .put(
          Uri.parse('${ApiConstants.ungTuyen}/invitations/respond/$idUngTuyen'),
          headers: _headers,
          body: jsonEncode({'phanHoi': response}),
        )
        .timeout(const Duration(seconds: 15));

    if (apiResponse.statusCode != 200) {
      throw InvitationException(
        _errorMessage('Không phản hồi được lời mời', apiResponse),
      );
    }
  }

  static Future<List<Map<String, dynamic>>> getNtdNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getString(_notificationsKey) ?? '[]';
    final List<dynamic> list = jsonDecode(raw);
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> saveNtdNotifications(
    List<Map<String, dynamic>> notifications,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notificationsKey, jsonEncode(notifications));
  }

  static Future<int> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId') ?? 0;
  }

  static String _errorMessage(String prefix, http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();
        if (message != null && message.trim().isNotEmpty) {
          return '$prefix: $message';
        }
      }
    } catch (_) {}

    return '$prefix: ${response.statusCode} | ${response.body}';
  }
}
