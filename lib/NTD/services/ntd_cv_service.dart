import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../UngVien/utils/api_constants.dart';

class NtdCvService {
  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  Future<List<Map<String, dynamic>>> getAllPublicCvs() async {
    final response = await http
        .get(
          Uri.parse('${ApiConstants.hoSoCv}/dang-tim-viec'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Lỗi tải CV: ${response.statusCode} | ${response.body}');
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list = decoded is List ? decoded : [];

    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getCvsByTinTuyenDung(
    int idTinTuyenDung,
  ) async {
    final response = await http
        .get(
          Uri.parse('${ApiConstants.ungTuyen}/by-tin/$idTinTuyenDung'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi tải danh sách CV ứng tuyển: ${response.statusCode} | ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list = decoded is List ? decoded : [];

    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getCvsByNtdTaiKhoan(int idTaiKhoan) async {
    final response = await http
        .get(
          Uri.parse('${ApiConstants.ungTuyen}/by-ntd-taikhoan/$idTaiKhoan'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi tải danh sách CV ứng tuyển: ${response.statusCode} | ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list = decoded is List ? decoded : [];

    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getCvById(int idCv) async {
    final response = await http
        .get(
          Uri.parse('${ApiConstants.ungTuyen}/detail-cv/$idCv'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 404) {
      throw Exception('Không tìm thấy CV');
    }

    if (response.statusCode != 200) {
      throw Exception('Lỗi tải CV: ${response.statusCode} | ${response.body}');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    return data;
  }

  Future<void> updateApplicationStatus({
    required int idUngTuyen,
    required String trangThai,
  }) async {
    final response = await http
        .put(
          Uri.parse('${ApiConstants.ungTuyen}/update-status/$idUngTuyen'),
          headers: _headers,
          body: jsonEncode({'trangThai': trangThai}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi cập nhật trạng thái: ${response.statusCode} | ${response.body}',
      );
    }
  }
}
