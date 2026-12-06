import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin_overview_model.dart';
import 'package:do_an_mobile/UngVien/utils/api_constants.dart';
class AdminOverviewService {
  static String get _base => ApiConstants.baseUrl;

  Future<AdminOverviewModel> fetchThongKe() async {
    try {
      final response = await http.get(Uri.parse('$_base/admin/thong-ke'));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return AdminOverviewModel.fromJson(json);
      } else {
        throw Exception('Không thể tải thống kê');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }
}